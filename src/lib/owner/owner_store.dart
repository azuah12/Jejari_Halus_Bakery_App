import 'package:flutter/foundation.dart';

/// Ainin's part: FR-09, FR-10, FR-13 and FR-SUS-01.
/// Orders are SAMPLE data until the checkout and Firebase are connected.

/// Order statuses (FR-10, BR-08).
class Status {
  static const received = 'Order Received';
  static const awaitingPayment = 'Awaiting Payment Confirmation';
  static const confirmed = 'Order Confirmed';
  static const preparing = 'Preparing Order';
  static const readyForPickup = 'Ready for Pickup';
  static const outForDelivery = 'Out for Delivery';
  static const completed = 'Completed';
  static const rejected = 'Rejected';
}

class Product {
  Product(this.name, this.price, {this.isAvailable = true});

  String name;
  double price;
  bool isAvailable;
}

class Order {
  Order({
    required this.reference,
    required this.customer,
    required this.phone,
    required this.items,
    required this.total,
    required this.requiredDate,
    this.isPreorder = false,
    this.isDelivery = false,
    this.isQr = false,
    this.status = Status.received,
  });

  final String reference;
  final String customer;
  final String phone;

  /// Product name and quantity.
  final Map<String, int> items;
  final double total;
  final DateTime requiredDate;
  final bool isPreorder;
  final bool isDelivery;
  final bool isQr;
  String status;

  int get itemCount => items.values.fold(0, (a, b) => a + b);
}

class OwnerStore extends ChangeNotifier {
  OwnerStore(this.orders);

  factory OwnerStore.sample(DateTime today) => OwnerStore([
    Order(
      reference: 'JH-018',
      customer: 'Aina Lee',
      phone: '012-345 6789',
      items: {'Strawberry Cloud Cake': 2, 'Vanilla Cupcake Box (6)': 2},
      total: 184,
      requiredDate: today,
      isQr: true,
    ),
    Order(
      reference: 'JH-017',
      customer: 'Farah',
      phone: '013-222 1111',
      items: {'Vanilla Cupcake Box (6)': 12},
      total: 288,
      requiredDate: today.add(const Duration(days: 2)),
      isPreorder: true,
      isDelivery: true,
    ),
  ]);

  final List<Order> orders;
  final Map<String, int> _plans = {};

  final List<Product> catalogue = [
    Product('Strawberry Cloud Cake', 68),
    Product('Chocolate Fudge Cake', 75),
    Product('Vanilla Cupcake Box (6)', 24),
    Product('Macaron Box (6)', 30, isAvailable: false),
  ];

  List<String> get products => [for (final p in catalogue) p.name];

  /// Adds a product, or updates it when [existing] is given (FR-02).
  void saveProduct(Product? existing, String name, double price, bool open) {
    if (name.trim().isEmpty || price <= 0) return;
    if (existing == null) {
      catalogue.add(Product(name.trim(), price, isAvailable: open));
    } else {
      existing
        ..name = name.trim()
        ..price = price
        ..isAvailable = open;
    }
    notifyListeners();
  }

  void deleteProduct(Product product) {
    catalogue.remove(product);
    notifyListeners();
  }

  void _move(Order order, String status) {
    order.status = status;
    notifyListeners();
  }

  void accept(Order order) {
    if (order.status != Status.received) return;
    _move(order, order.isQr ? Status.awaitingPayment : Status.confirmed);
  }

  void verifyReceipt(Order order) {
    if (order.status != Status.awaitingPayment) return;
    _move(order, Status.confirmed);
  }

  bool canReject(Order order) =>
      order.status == Status.received || order.status == Status.awaitingPayment;

  void reject(Order order) {
    if (canReject(order)) _move(order, Status.rejected);
  }

  String? nextStatus(Order order) => switch (order.status) {
    Status.confirmed => Status.preparing,
    Status.preparing =>
      order.isDelivery ? Status.outForDelivery : Status.readyForPickup,
    Status.readyForPickup || Status.outForDelivery => Status.completed,
    _ => null,
  };

  void advance(Order order) {
    final next = nextStatus(order);
    if (next != null) _move(order, next);
  }

  // ---- FR-SUS-01: planned quantity against accepted orders ----

  static bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  String _key(String product, DateTime d) =>
      '$product|${d.year}-${d.month}-${d.day}';

  int planned(String product, DateTime date) =>
      _plans[_key(product, date)] ?? 0;

  void setPlanned(String product, DateTime date, int quantity) {
    _plans[_key(product, date)] = quantity < 0 ? 0 : quantity;
    notifyListeners();
  }

  int accepted(String product, DateTime date) => orders
      .where(
        (o) =>
            _sameDay(o.requiredDate, date) &&
            o.status != Status.received &&
            o.status != Status.rejected,
      )
      .fold(0, (sum, o) => sum + (o.items[product] ?? 0));
}
