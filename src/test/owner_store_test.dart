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
}
