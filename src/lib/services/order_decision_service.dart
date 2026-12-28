import 'package:flutter/foundation.dart';

import '../owner/owner_store.dart';

enum OrderDecisionKind { accept, reject }

class OrderDecisionRecord {
  const OrderDecisionRecord({
    required this.orderReference,
    required this.kind,
    this.rejectionReason = '',
  });

  final String orderReference;
  final OrderDecisionKind kind;
  final String rejectionReason;
}

abstract interface class OrderDecisionRepository {
  Future<void> saveDecision(OrderDecisionRecord decision);
}

/// Local demo repository only; decisions are not durable or remotely saved.
class InMemoryOrderDecisionRepository implements OrderDecisionRepository {
  final List<OrderDecisionRecord> decisions = [];

  @override
  Future<void> saveDecision(OrderDecisionRecord decision) async {
    decisions.add(decision);
  }
}

enum OrderDecisionResult { saved, alreadySaving, notAllowed, saveFailed }

class OrderDecisionTransitionException implements Exception {
  const OrderDecisionTransitionException(this.cause);

  final Object cause;

  @override
  String toString() =>
      'The decision was saved, but applying it to the local order failed: $cause';
}

class OrderDecisionService extends ChangeNotifier {
  OrderDecisionService({required this.store, required this.repository});

  final OwnerStore store;
  final OrderDecisionRepository repository;
  final Set<String> _savingOrderReferences = {};
  final Set<String> _persistedDecisionKeys = {};

  bool isSaving(Order order) =>
      _savingOrderReferences.contains(order.reference);

  Future<OrderDecisionResult> accept(Order order) => _decide(
    order,
    OrderDecisionRecord(
      orderReference: order.reference,
      kind: OrderDecisionKind.accept,
    ),
    allowed: () => store.canAccept(order),
    apply: () => store.accept(order),
  );

  Future<OrderDecisionResult> reject(Order order, {String reason = ''}) {
    final trimmedReason = reason.trim();
    return _decide(
      order,
      OrderDecisionRecord(
        orderReference: order.reference,
        kind: OrderDecisionKind.reject,
        rejectionReason: trimmedReason,
      ),
      allowed: () => store.canReject(order),
      apply: () => store.reject(order, reason: trimmedReason),
    );
  }

  Future<OrderDecisionResult> _decide(
    Order order,
    OrderDecisionRecord decision, {
    required bool Function() allowed,
    required VoidCallback apply,
  }) async {
    if (isSaving(order)) return OrderDecisionResult.alreadySaving;
    final decisionKey = '${order.reference}:${decision.kind.name}';
    if (_persistedDecisionKeys.contains(decisionKey)) {
      return OrderDecisionResult.notAllowed;
    }
    if (!allowed()) return OrderDecisionResult.notAllowed;

    _savingOrderReferences.add(order.reference);
    notifyListeners();
    try {
      try {
        await repository.saveDecision(decision);
      } catch (_) {
        return OrderDecisionResult.saveFailed;
      }

      _persistedDecisionKeys.add(decisionKey);
      try {
        apply();
      } catch (error) {
        throw OrderDecisionTransitionException(error);
      }
      return OrderDecisionResult.saved;
    } finally {
      _savingOrderReferences.remove(order.reference);
      notifyListeners();
    }
  }
}
