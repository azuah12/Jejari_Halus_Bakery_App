import 'package:flutter_test/flutter_test.dart';
import 'package:src/owner/owner_store.dart';

void main() {
  final today = DateTime(2026, 12, 24);
  late OwnerStore store;

  setUp(() => store = OwnerStore.sample(today));

  test('FR-10 cash delivery order moves in the right order', () {
    final order = store.orders.last;
    store.accept(order);
    expect(order.status, Status.confirmed);
    store.advance(order);
    store.advance(order);
    expect(order.status, Status.outForDelivery);
  });

  test('FR-13 QR order waits for the receipt check', () {
    final order = store.orders.first;
    store.accept(order);
    expect(order.status, Status.awaitingPayment);
    store.verifyReceipt(order);
    expect(order.status, Status.confirmed);
  });

  test('FR-SUS-01 planned 20, accepted 12, leaves 8', () {
    const product = 'Vanilla Cupcake Box (6)';
    final day = today.add(const Duration(days: 2));
    store.setPlanned(product, day, 20);
    expect(store.accepted(product, day), 0);
    store.accept(store.orders.last);
    expect(store.planned(product, day) - store.accepted(product, day), 8);
  });

  test('Owner can reject an incoming order and retain the reason', () {
    final order = store.orders.last;
    store.reject(order, reason: 'Fully booked for that date');
    expect(order.status, Status.rejected);
    expect(order.rejectionReason, 'Fully booked for that date');
    expect(store.rejectedOrders, contains(order));
  });

  test('Owner can add and edit product details', () {
    store.saveProduct(
      null,
      'Lemon Tart',
      18,
      true,
      description: 'Fresh lemon tart',
      stock: 6,
    );
    final product = store.catalogue.last;
    expect(product.name, 'Lemon Tart');
    expect(product.stock, 6);
    store.saveProduct(
      product,
      'Mini Lemon Tart',
      20,
      false,
      description: 'Updated recipe',
      stock: 3,
    );
    expect(product.name, 'Mini Lemon Tart');
    expect(product.price, 20);
    expect(product.isAvailable, isFalse);
    expect(product.stock, 3);
  });

  test('Receipt approval confirms the QR order', () {
    final order = store.orders.first;
    expect(order.receiptStatus, ReceiptStatus.pending);
    store.verifyReceipt(order);
    expect(order.receiptStatus, ReceiptStatus.approved);
    expect(order.status, Status.confirmed);
  });

  test('Rejecting a payment receipt rejects its order', () {
    final order = store.orders.first;
    store.rejectReceipt(order, reason: 'Payment amount does not match');
    expect(order.receiptStatus, ReceiptStatus.rejected);
    expect(order.status, Status.rejected);
    expect(order.rejectionReason, 'Payment amount does not match');
  });
}

// Owner-side product and rejection workflows.
