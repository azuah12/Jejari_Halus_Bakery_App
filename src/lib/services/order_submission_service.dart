import 'package:flutter/foundation.dart';

import '../models/order_draft.dart';

class OrderSubmissionRequest {
  OrderSubmissionRequest({
    required this.draft,
    required Map<String, int> itemQuantities,
    this.packaging = 'Standard',
  }) : itemQuantities = Map.unmodifiable(itemQuantities);

  final OrderDraft draft;
  final Map<String, int> itemQuantities;
  final String packaging;
}

abstract interface class OrderSubmissionService {
  /// Returns an order reference only after the configured submission succeeds.
  Future<String> submit(OrderSubmissionRequest request);
}

/// One recorded status change for an order.
class OrderTrackingEvent {
  const OrderTrackingEvent({required this.status, required this.occurredAt});

  final String status;
  final DateTime occurredAt;
}

/// Current order status and its recorded history.
class OrderTrackingSnapshot {
  OrderTrackingSnapshot({
    required this.currentStatus,
    required List<OrderTrackingEvent> events,
    this.rejectionReason,
  }) : events = List.unmodifiable(events);

  final String currentStatus;
  final List<OrderTrackingEvent> events;
  final String? rejectionReason;
}

/// Optional tracking capability supplied by order submission services.
abstract interface class OrderTrackingSource {
  Listenable get trackingListenable;

  OrderTrackingSnapshot? trackingFor(String reference);
}

class OrderSubmissionUnavailable implements Exception {
  const OrderSubmissionUnavailable();

  String get customerMessage =>
      'Order submission is not configured. Your order has NOT been submitted. '
      'Your details and cart are still here.';

  @override
  String toString() => customerMessage;
}

/// Default until the separately managed backend integration is available.
class UnconfiguredOrderSubmissionService implements OrderSubmissionService {
  const UnconfiguredOrderSubmissionService();

  @override
  Future<String> submit(OrderSubmissionRequest request) async {
    throw const OrderSubmissionUnavailable();
  }
}
