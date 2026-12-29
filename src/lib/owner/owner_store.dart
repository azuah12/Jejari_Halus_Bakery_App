import 'package:flutter/foundation.dart';

import '../models/packaging.dart';

/// Demo owner-side data store. Connect this store to Firebase/API services
/// before using it with real customer orders or payment receipts.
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

class ReceiptStatus {
  static const pending = 'Pending Review';
  static const approved = 'Approved';
  static const rejected = 'Rejected';
  static const replacement = 'Replacement Requested';
}

class StatusEvent {
  StatusEvent(this.label, this.time);

  final String label;
  final DateTime time;
}

/// Typed record of a real status transition, separate from owner-facing text.
class OrderStatusChangeEvent {
  const OrderStatusChangeEvent({
    required this.id,
    required this.orderReference,
    required this.status,
    required this.occurredAt,
  });

  final String id;
  final String orderReference;
  final String status;
  final DateTime occurredAt;
}

class Product {
  Product(
    this.name,
    this.price, {
    String? id,
    this.description = '',
    this.stock = 0,
    this.isAvailable = true,
    this.category = 'Cakes',
    this.image,
    this.imageAsset,
    this.imageName,
  }) : id = id ?? _newProductId();

  static int _generatedId = 0;
  static String _newProductId() =>
      'owner-product-${DateTime.now().microsecondsSinceEpoch}-${_generatedId++}';

  final String id;
  String category;
  Uint8List? image;
  String? imageAsset;
  String? imageName;
  String name;
  double price;
  String description;
  int stock;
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
    this.deliveryAddress,
    this.isQr = false,
    this.status = Status.received,
    this.receiptFileName = 'receipt_192.jpg',
    this.paymentReference = 'QR-20261016-0192',
    this.paidAmount,
    this.receiptStatus = ReceiptStatus.pending,
    this.rejectionReason = '',
    this.packaging = 'Standard',
    DateTime? createdAt,
  }) {
    final start = createdAt ?? DateTime.now();
    history.add(StatusEvent(Status.received, start));
    if (status != Status.received) history.add(StatusEvent(status, start));
  }

  final List<StatusEvent> history = [];
  Uint8List? receiptImage;

  final String reference;
  final String customer;
  final String phone;
  final Map<String, int> items;
  final double total;
  final DateTime requiredDate;
  final bool isPreorder;
  final bool isDelivery;
  final String? deliveryAddress;
  final bool isQr;
  String status;
  String receiptFileName;
  String paymentReference;
  double? paidAmount;
  String receiptStatus;
  String rejectionReason;
  final String packaging;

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
      requiredDate: DateTime(today.year, today.month, today.day, 13),
      isQr: true,
      status: Status.awaitingPayment,
      paidAmount: 184,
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
  final List<OrderStatusChangeEvent> _statusChangeEvents = [];
  int _statusChangeSequence = 0;

  List<OrderStatusChangeEvent> get statusChangeEvents =>
      List.unmodifiable(_statusChangeEvents);

  /// In-app messages shown to the customer (FR-11).
  final List<String> notifications = [];

  /// Adds a customer submission without applying any owner status transition.
  /// New orders are already created with [Status.received] and their initial
  /// history event by [Order].
  void addSubmittedOrder(Order order) {
    if (order.status != Status.received) {
      throw ArgumentError.value(order.status, 'order.status');
    }
    if (orders.any((existing) => existing.reference == order.reference)) {
      throw StateError('An order with reference ${order.reference} exists.');
    }
    orders.insert(0, order);
    notifyListeners();
  }

  final List<Product> catalogue = [
    Product(
      'Strawberry Cloud Cake',
      68,
      id: '1',
      description: 'Soft vanilla sponge with strawberry cream.',
      stock: 8,
      imageAsset: 'assets/images/strawberry.png',
    ),
    Product(
      'Chocolate Fudge Cake',
      75,
      id: '2',
      description: 'Rich chocolate cake with fudge topping.',
      stock: 5,
      imageAsset: 'assets/images/chocolate.png',
    ),
    Product(
      'Vanilla Cupcake Box (6)',
      24,
      id: '3',
      category: 'Cupcakes',
      description: 'Six fluffy vanilla cupcakes.',
      stock: 12,
      imageAsset: 'assets/images/cupcakes.png',
    ),
    Product(
      'Macaron Box (6)',
      30,
      id: '4',
      category: 'Macarons',
      description: 'Six assorted handmade macarons.',
      stock: 0,
      isAvailable: false,
      imageAsset: 'assets/images/macarons.png',
    ),
  ];
  Map<String, int> weeklyPackaging(DateTime now) {
    final monday = DateTime(now.year, now.month, now.day - (now.weekday - 1));
    final nextMonday = DateTime(monday.year, monday.month, monday.day + 7);
    final totals = {for (final option in Packaging.all) option: 0};
    for (final order in orders) {
      final placed = order.history.first.time;
      if (order.status != Status.rejected &&
          !placed.isBefore(monday) &&
          placed.isBefore(nextMonday)) {
        totals[order.packaging] = (totals[order.packaging] ?? 0) + 1;
      }
    }
    return totals;
  }

  /// Replaces the local catalogue with products retrieved from Firestore.
  void replaceCatalogue(List<Product> products) {
    catalogue
      ..clear()
      ..addAll(products);

    notifyListeners();
  }

  List<String> get products => [for (final p in catalogue) p.name];
  List<Order> get receiptsToReview => orders
      .where(
        (o) =>
            o.isQr &&
            o.receiptStatus == ReceiptStatus.pending &&
            o.status == Status.awaitingPayment,
      )
      .toList();
  List<Order> get rejectedOrders =>
      orders.where((o) => o.status == Status.rejected).toList();

  void saveProduct(
    Product? existing,
    String name,
    double price,
    bool open, {
    String description = '',
    int stock = 0,
    String? category,
    Uint8List? image,
    String? imageName,
  }) {
    if (name.trim().isEmpty || price <= 0 || stock < 0) return;
    if (existing == null) {
      catalogue.add(
        Product(
          name.trim(),
          price,
          category: category ?? 'Cakes',
          description: description.trim(),
          stock: stock,
          isAvailable: open,
          image: image,
          imageName: imageName,
        ),
      );
    } else {
      existing
        ..name = name.trim()
        ..price = price
        ..description = description.trim()
        ..stock = stock
        ..isAvailable = open
        ..category = category ?? existing.category
        ..image = image ?? existing.image
        ..imageName = imageName ?? existing.imageName;
    }
    notifyListeners();
  }

  void deleteProduct(Product product) {
    catalogue.remove(product);
    notifyListeners();
  }

  void _move(Order order, String status) {
    final now = DateTime.now();

    final previous = _statusChangeEvents.isEmpty
        ? null
        : _statusChangeEvents.last.occurredAt;

    final occurredAt = previous != null && !now.isAfter(previous)
        ? previous.add(const Duration(microseconds: 1))
        : now;

    order.status = status;
    order.history.add(StatusEvent(status, occurredAt));
    notifications.insert(0, 'Order ${order.reference}: $status');

    _statusChangeEvents.add(
      OrderStatusChangeEvent(
        id: 'owner-status-${++_statusChangeSequence}',
        orderReference: order.reference,
        status: status,
        occurredAt: occurredAt,
      ),
    );

    notifyListeners();
  }

  /// The owner asks for a clearer or correct receipt. The order waits.
  void requestReplacement(Order order) {
    if (order.receiptStatus != ReceiptStatus.pending ||
        order.status != Status.awaitingPayment) {
      return;
    }
    order.receiptStatus = ReceiptStatus.replacement;
    order.history.add(
      StatusEvent('Replacement receipt requested', DateTime.now()),
    );
    notifications.insert(
      0,
      'Order ${order.reference}: please upload a new payment receipt',
    );
    notifyListeners();
  }

  /// The customer sends the new receipt; it goes back to the owner.
  void submitReplacement(Order order, String fileName, Uint8List bytes) {
    if (order.receiptStatus != ReceiptStatus.replacement) return;
    order
      ..receiptFileName = fileName
      ..receiptImage = bytes
      ..receiptStatus = ReceiptStatus.pending;
    order.history.add(
      StatusEvent('Replacement receipt uploaded', DateTime.now()),
    );
    notifyListeners();
  }

  double priceOf(String name) {
    for (final p in catalogue) {
      if (p.name == name) return p.price;
    }
    return 0;
  }

  bool canAccept(Order order) => order.status == Status.received;

  void accept(Order order) {
    if (!canAccept(order)) return;
    _move(order, order.isQr ? Status.awaitingPayment : Status.confirmed);
  }

  void verifyReceipt(Order order) {
    if (order.status != Status.awaitingPayment ||
        order.receiptStatus != ReceiptStatus.pending) {
      return;
    }

    order.receiptStatus = ReceiptStatus.approved;
    _move(order, Status.confirmed);
  }

  void rejectReceipt(Order order, {String reason = ''}) {
    if (order.receiptStatus != ReceiptStatus.pending) return;
    order
      ..receiptStatus = ReceiptStatus.rejected
      ..rejectionReason = reason.trim();
    _move(order, Status.rejected);
  }

  bool canReject(Order order) =>
      order.status == Status.received || order.status == Status.awaitingPayment;

  void reject(Order order, {String reason = ''}) {
    if (!canReject(order)) return;
    order.rejectionReason = reason.trim();
    if (order.isQr && order.receiptStatus == ReceiptStatus.pending) {
      order.receiptStatus = ReceiptStatus.rejected;
    }
    _move(order, Status.rejected);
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
