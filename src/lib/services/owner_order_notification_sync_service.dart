import 'dart:async';

import '../models/customer_notification.dart';
import '../owner/owner_store.dart';
import 'notification_service.dart';

/// Copies new in-session owner status transitions into local customer storage.
/// This bridge does not provide remote or real-time notification delivery.
class OwnerOrderNotificationSyncService {
  OwnerOrderNotificationSyncService({
    required this.ownerStore,
    required this.notificationService,
  }) : _lastSeenEventCount = ownerStore.statusChangeEvents.length {
    ownerStore.addListener(_handleOwnerStoreChange);
  }

  final OwnerStore ownerStore;
  final NotificationService notificationService;
  final List<OrderStatusChangeEvent> _pending = [];
  final Set<String> _queuedEventIds = {};
  int _lastSeenEventCount;
  int _retrySeconds = 1;
  bool _disposed = false;
  Future<void>? _activeDrain;
  Timer? _retryTimer;
  Object? _lastPersistenceError;

  int get pendingCount => _pending.length;
  Object? get lastPersistenceError => _lastPersistenceError;

  void _handleOwnerStoreChange() {
    final events = ownerStore.statusChangeEvents;
    while (_lastSeenEventCount < events.length) {
      final event = events[_lastSeenEventCount++];
      if (_queuedEventIds.add(event.id)) _pending.add(event);
    }
    unawaited(_drain());
  }

  /// Waits for currently queued notifications to persist or for a storage
  /// failure to be recorded while keeping that event queued for retry.
  Future<void> flush() => _drain();

  /// Tries queued events again immediately, useful after storage recovers.
  Future<void> retryPending() {
    _retryTimer?.cancel();
    _retryTimer = null;
    return _drain();
  }

  Future<void> _drain() {
    if (_disposed || _pending.isEmpty) return Future<void>.value();
    final active = _activeDrain;
    if (active != null) return active;

    final drain = _drainQueue();
    _activeDrain = drain;
    unawaited(
      drain.whenComplete(() {
        if (identical(_activeDrain, drain)) _activeDrain = null;
      }),
    );
    return drain;
  }

  Future<void> _drainQueue() async {
    while (_pending.isNotEmpty && !_disposed) {
      final event = _pending.first;
      try {
        await notificationService.addNotification(_notificationFor(event));
        _pending.removeAt(0);
        _queuedEventIds.remove(event.id);
        _lastPersistenceError = null;
        _retrySeconds = 1;
        _retryTimer?.cancel();
        _retryTimer = null;
      } catch (error) {
        // Keep the event at the queue head. A later event or the retry timer
        // can try again without losing or reordering it.
        _lastPersistenceError = error;
        _scheduleRetry();
        return;
      }
    }
  }

  void _scheduleRetry() {
    if (_disposed || _retryTimer != null) return;
    _retryTimer = Timer(Duration(seconds: _retrySeconds), () {
      _retryTimer = null;
      unawaited(_drain());
    });
    _retrySeconds = _retrySeconds < 30 ? _retrySeconds * 2 : 30;
  }

  CustomerNotification _notificationFor(OrderStatusChangeEvent event) {
    final (message, type) = switch (event.status) {
      Status.confirmed => (
        'Your order has been accepted by the bakery.',
        NotificationType.orderAccepted,
      ),
      Status.awaitingPayment => (
        'Your order has been accepted and is awaiting payment confirmation.',
        NotificationType.orderAccepted,
      ),
      Status.rejected => (
        'Your order has been rejected by the bakery.',
        NotificationType.orderRejected,
      ),
      Status.preparing => (
        'Your order is now being prepared.',
        NotificationType.statusUpdate,
      ),
      Status.readyForPickup => (
        'Your order is ready for pickup.',
        NotificationType.statusUpdate,
      ),
      Status.outForDelivery => (
        'Your order is out for delivery.',
        NotificationType.statusUpdate,
      ),
      Status.completed => (
        'Your order has been completed. Thank you for ordering!',
        NotificationType.statusUpdate,
      ),
      _ => (
        'Your order status has been updated to ${event.status}.',
        NotificationType.statusUpdate,
      ),
    };

    return CustomerNotification(
      id: 'owner-status-${event.id}',
      orderReference: event.orderReference,
      message: message,
      type: type,
      createdAt: event.occurredAt,
    );
  }

  void dispose() {
    if (_disposed) return;
    _disposed = true;
    _retryTimer?.cancel();
    _retryTimer = null;
    ownerStore.removeListener(_handleOwnerStoreChange);
  }
}
