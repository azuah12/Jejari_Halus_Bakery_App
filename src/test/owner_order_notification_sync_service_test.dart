import 'package:flutter_test/flutter_test.dart';
import 'package:src/models/customer_notification.dart';
import 'package:src/owner/owner_store.dart';
import 'package:src/services/notification_service.dart';
import 'package:src/services/owner_order_notification_sync_service.dart';

class _MemoryPreferences implements NotificationPreferences {
  final Map<String, String> values = {};

  @override
  Future<String?> getString(String key) async => values[key];

  @override
  Future<bool> setString(String key, String value) async {
    values[key] = value;
    return true;
  }
}

Order _order({String reference = 'JH-TEST', bool isQr = false}) => Order(
  reference: reference,
  customer: 'Customer',
  phone: '0123456789',
  items: const {'Cake': 1},
  total: 68,
  requiredDate: DateTime(2030, 1, 1),
  isQr: isQr,
);

LocalNotificationService _notifications(NotificationPreferences preferences) =>
    LocalNotificationService(
      preferences: preferences,
      demoNotifications: const [],
    );

void main() {
  test(
    'COD acceptance creates an accepted notification with event timestamp',
    () async {
      final order = _order();
      final store = OwnerStore([order]);
      final preferences = _MemoryPreferences();
      final notificationService = _notifications(preferences);
      final bridge = OwnerOrderNotificationSyncService(
        ownerStore: store,
        notificationService: notificationService,
      );
      addTearDown(bridge.dispose);

      store.accept(order);
      final event = store.statusChangeEvents.single;
      await bridge.flush();
      final notification =
          (await notificationService.loadNotifications()).single;

      expect(order.status, Status.confirmed);
      expect(notification.type, NotificationType.orderAccepted);
      expect(
        notification.message,
        'Your order has been accepted by the bakery.',
      );
      expect(notification.orderReference, order.reference);
      expect(notification.createdAt, event.occurredAt);
    },
  );

  test('QR acceptance creates awaiting-payment notification', () async {
    final order = _order(isQr: true);
    final store = OwnerStore([order]);
    final notificationService = _notifications(_MemoryPreferences());
    final bridge = OwnerOrderNotificationSyncService(
      ownerStore: store,
      notificationService: notificationService,
    );
    addTearDown(bridge.dispose);

    store.accept(order);
    await bridge.flush();
    final notification = (await notificationService.loadNotifications()).single;

    expect(order.status, Status.awaitingPayment);
    expect(notification.type, NotificationType.orderAccepted);
    expect(
      notification.message,
      'Your order has been accepted and is awaiting payment confirmation.',
    );
  });

  test('rejection creates a rejected notification', () async {
    final order = _order();
    final store = OwnerStore([order]);
    final notificationService = _notifications(_MemoryPreferences());
    final bridge = OwnerOrderNotificationSyncService(
      ownerStore: store,
      notificationService: notificationService,
    );
    addTearDown(bridge.dispose);

    store.reject(order, reason: 'Capacity');
    await bridge.flush();
    final notification = (await notificationService.loadNotifications()).single;

    expect(notification.type, NotificationType.orderRejected);
    expect(notification.message, 'Your order has been rejected by the bakery.');
    expect(notification.orderReference, order.reference);
  });

  test(
    'status progression persists each event once and retains older records',
    () async {
      final order = _order(reference: 'JH-MULTI');
      final store = OwnerStore([order]);
      final preferences = _MemoryPreferences();
      final notificationService = _notifications(preferences);
      final older = CustomerNotification(
        id: 'older-saved',
        orderReference: 'JH-OLD',
        message: 'Previously saved update',
        type: NotificationType.statusUpdate,
        createdAt: DateTime(2029, 1, 1),
        isRead: true,
      );
      await notificationService.saveNotifications([older]);
      final bridge = OwnerOrderNotificationSyncService(
        ownerStore: store,
        notificationService: notificationService,
      );
      addTearDown(bridge.dispose);

      store.accept(order);
      store.advance(order);
      store.advance(order);
      await bridge.flush();
      store.notifyListeners(); // Repeated store notifications must not replay events.
      await bridge.flush();

      final saved = await _notifications(preferences).loadNotifications();
      final orderUpdates = saved
          .where(
            (notification) => notification.orderReference == order.reference,
          )
          .toList();
      expect(orderUpdates, hasLength(3));
      expect(orderUpdates.map((item) => item.type), [
        NotificationType.statusUpdate,
        NotificationType.statusUpdate,
        NotificationType.orderAccepted,
      ]);
      expect(orderUpdates.map((item) => item.createdAt), [
        store.statusChangeEvents[2].occurredAt,
        store.statusChangeEvents[1].occurredAt,
        store.statusChangeEvents[0].occurredAt,
      ]);
      expect(saved.where((item) => item.id == older.id).single.isRead, isTrue);
    },
  );

  test(
    'sample order history does not produce new customer notifications',
    () async {
      final store = OwnerStore.sample(DateTime(2030, 1, 1));
      final notificationService = _notifications(_MemoryPreferences());
      final bridge = OwnerOrderNotificationSyncService(
        ownerStore: store,
        notificationService: notificationService,
      );
      addTearDown(bridge.dispose);

      await bridge.flush();
      expect(await notificationService.loadNotifications(), isEmpty);
    },
  );

  test('persistence failure is retained for retry without throwing', () async {
    final order = _order();
    final store = OwnerStore([order]);
    final storage = _notifications(_MemoryPreferences());
    final flakyService = _FailOnceNotificationService(storage);
    final bridge = OwnerOrderNotificationSyncService(
      ownerStore: store,
      notificationService: flakyService,
    );
    addTearDown(bridge.dispose);

    store.accept(order);
    await bridge.flush();
    expect(bridge.pendingCount, 1);
    expect(bridge.lastPersistenceError, isNotNull);

    await bridge.retryPending();
    expect(bridge.pendingCount, 0);
    expect(await storage.getUnreadCount(), 1);
  });
}

class _FailOnceNotificationService implements NotificationService {
  _FailOnceNotificationService(this.delegate);

  final NotificationService delegate;
  bool _fail = true;

  @override
  Future<void> addNotification(CustomerNotification notification) async {
    if (_fail) {
      _fail = false;
      throw StateError('temporary preferences failure');
    }
    await delegate.addNotification(notification);
  }

  @override
  Future<int> getUnreadCount() => delegate.getUnreadCount();

  @override
  Future<List<CustomerNotification>> loadNotifications() =>
      delegate.loadNotifications();

  @override
  Future<void> markAllAsRead() => delegate.markAllAsRead();

  @override
  Future<void> markAsRead(String notificationId) =>
      delegate.markAsRead(notificationId);

  @override
  Future<void> saveNotifications(List<CustomerNotification> notifications) =>
      delegate.saveNotifications(notifications);
}
