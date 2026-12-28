import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:src/owner/owner_store.dart';
import 'package:src/services/order_decision_service.dart';

Order _order({bool isQr = false, String rejectionReason = ''}) => Order(
  reference: 'JH-901',
  customer: 'Test Customer',
  phone: '012-345 6789',
  items: const {'Vanilla Cupcake Box (6)': 1},
  total: 24,
  requiredDate: DateTime(2026, 12, 24),
  isQr: isQr,
  rejectionReason: rejectionReason,
);

class _TestRepository implements OrderDecisionRepository {
  final List<OrderDecisionRecord> decisions = [];
  bool failNextSave = false;
  Completer<void>? saveGate;
  Completer<void>? saveStarted;

  @override
  Future<void> saveDecision(OrderDecisionRecord decision) async {
    saveStarted?.complete();
    final gate = saveGate;
    if (gate != null) await gate.future;
    if (failNextSave) {
      failNextSave = false;
      throw StateError('Save failed');
    }
    decisions.add(decision);
  }
}

class _ThrowingAcceptStore extends OwnerStore {
  _ThrowingAcceptStore(super.orders);

  @override
  void accept(Order order) => throw StateError('Transition failed');
}

void main() {
  late Order order;
  late OwnerStore store;
  late _TestRepository repository;
  late OrderDecisionService service;

  setUp(() {
    order = _order();
    store = OwnerStore([order]);
    repository = _TestRepository();
    service = OrderDecisionService(store: store, repository: repository);
  });

  tearDown(() => service.dispose());

  test('successfully accepts a COD order', () async {
    final result = await service.accept(order);

    expect(result, OrderDecisionResult.saved);
    expect(order.status, Status.confirmed);
    expect(order.history, hasLength(2));
    expect(store.notifications, ['Order JH-901: ${Status.confirmed}']);
  });

  test('successfully accepts a QR order into receipt confirmation', () async {
    order = _order(isQr: true);
    store = OwnerStore([order]);
    service.dispose();
    service = OrderDecisionService(store: store, repository: repository);

    final result = await service.accept(order);

    expect(result, OrderDecisionResult.saved);
    expect(order.status, Status.awaitingPayment);
    expect(store.notifications, ['Order JH-901: ${Status.awaitingPayment}']);
  });

  test('successfully rejects with an optional trimmed reason', () async {
    final result = await service.reject(order, reason: '  Fully booked  ');

    expect(result, OrderDecisionResult.saved);
    expect(order.status, Status.rejected);
    expect(order.rejectionReason, 'Fully booked');
    expect(repository.decisions.single.rejectionReason, 'Fully booked');
    expect(store.notifications, ['Order JH-901: ${Status.rejected}']);
  });

  test('failed acceptance preserves order state and emits no event', () async {
    repository.failNextSave = true;
    final historyLength = order.history.length;

    final result = await service.accept(order);

    expect(result, OrderDecisionResult.saveFailed);
    expect(order.status, Status.received);
    expect(order.history, hasLength(historyLength));
    expect(store.notifications, isEmpty);
  });

  test('failed rejection preserves status and existing reason', () async {
    order = _order(rejectionReason: 'Existing reason');
    store = OwnerStore([order]);
    service.dispose();
    service = OrderDecisionService(store: store, repository: repository);
    repository.failNextSave = true;
    final historyLength = order.history.length;

    final result = await service.reject(order, reason: 'New reason');

    expect(result, OrderDecisionResult.saveFailed);
    expect(order.status, Status.received);
    expect(order.rejectionReason, 'Existing reason');
    expect(order.history, hasLength(historyLength));
    expect(store.notifications, isEmpty);
  });

  test('retry after a failed save applies the decision once', () async {
    repository.failNextSave = true;
    expect(
      await service.reject(order, reason: '  Busy  '),
      OrderDecisionResult.saveFailed,
    );
    expect(order.status, Status.received);

    final retryResult = await service.reject(order, reason: '  Busy  ');

    expect(retryResult, OrderDecisionResult.saved);
    expect(order.rejectionReason, 'Busy');
    expect(order.status, Status.rejected);
    expect(order.history, hasLength(2));
    expect(store.notifications, ['Order JH-901: ${Status.rejected}']);
    expect(repository.decisions.single.rejectionReason, 'Busy');
  });

  test('duplicate decisions are blocked while a save is in progress', () async {
    final gate = Completer<void>();
    repository
      ..saveGate = gate
      ..saveStarted = Completer<void>();
    final firstDecision = service.accept(order);
    await repository.saveStarted!.future;

    final duplicateResult = await service.accept(order);
    expect(duplicateResult, OrderDecisionResult.alreadySaving);
    expect(service.isSaving(order), isTrue);

    gate.complete();
    expect(await firstDecision, OrderDecisionResult.saved);
    expect(repository.decisions, hasLength(1));
    expect(order.history, hasLength(2));
    expect(store.notifications, ['Order JH-901: ${Status.confirmed}']);
    expect(service.isSaving(order), isFalse);
  });

  test(
    'transition failure is distinct and cannot repeat the saved decision',
    () async {
      final throwingStore = _ThrowingAcceptStore([order]);
      final throwingService = OrderDecisionService(
        store: throwingStore,
        repository: repository,
      );
      addTearDown(throwingService.dispose);

      await expectLater(
        throwingService.accept(order),
        throwsA(isA<OrderDecisionTransitionException>()),
      );

      expect(repository.decisions, hasLength(1));
      expect(throwingService.isSaving(order), isFalse);
      expect(
        await throwingService.accept(order),
        OrderDecisionResult.notAllowed,
      );
      expect(repository.decisions, hasLength(1));
    },
  );

  test('owner store continues enforcing its transition guards', () async {
    order = _order(isQr: true);
    store = OwnerStore([order]);
    service.dispose();
    service = OrderDecisionService(store: store, repository: repository);
    await service.accept(order);

    expect(await service.accept(order), OrderDecisionResult.notAllowed);
    expect(await service.reject(order), OrderDecisionResult.saved);
    expect(order.status, Status.rejected);
    expect(repository.decisions, hasLength(2));
  });
}
