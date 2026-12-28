import 'package:flutter_test/flutter_test.dart';
import 'package:src/models/customer_notification.dart';
import 'package:src/services/notification_service.dart';

class _MemoryNotificationPreferences implements NotificationPreferences {
  final Map<String, String> values = {};

  @override
  Future<String?> getString(String key) async => values[key];

  @override
  Future<bool> setString(String key, String value) async {
    values[key] = value;
    return true;
  }
}

CustomerNotification _notification(
  String id, {
  DateTime? createdAt,
  bool isRead = false,
}) => CustomerNotification(
  id: id,
  orderReference: 'JH-$id',
  message: 'Update for $id',
  type: NotificationType.statusUpdate,
  createdAt: createdAt ?? DateTime(2026, 12, 24),
  isRead: isRead,
);

void main() {
  test('notification JSON round trip preserves all fields', () {
    final notification = CustomerNotification(
      id: 'n-1',
      orderReference: 'JH-018',
      message: 'Your order was accepted.',
      type: NotificationType.orderAccepted,
      createdAt: DateTime.utc(2026, 12, 24, 9, 30),
      isRead: true,
      isDemo: true,
    );

    final restored = CustomerNotification.fromJson(notification.toJson());

    expect(restored.id, notification.id);
    expect(restored.orderReference, notification.orderReference);
    expect(restored.message, notification.message);
    expect(restored.type, notification.type);
    expect(restored.createdAt, notification.createdAt);
    expect(restored.isRead, isTrue);
    expect(restored.isDemo, isTrue);
  });

  test('saves and loads notifications across service instances', () async {
    final storage = _MemoryNotificationPreferences();
    final service = LocalNotificationService(
      preferences: storage,
      demoNotifications: const [],
    );
    final saved = _notification('saved', isRead: true);

    await service.saveNotifications([saved]);
    final reopenedService = LocalNotificationService(
      preferences: storage,
      demoNotifications: [_notification('should-not-seed')],
    );

    final loaded = await reopenedService.loadNotifications();
    expect(loaded, hasLength(1));
    expect(loaded.single.id, 'saved');
    expect(loaded.single.isRead, isTrue);
  });

  test('seeds demo data only when storage has no saved data', () async {
    final storage = _MemoryNotificationPreferences();
    final demo = _notification('demo');
    final firstService = LocalNotificationService(
      preferences: storage,
      demoNotifications: [demo],
    );

    expect((await firstService.loadNotifications()).single.id, 'demo');
    await firstService.markAsRead('demo');

    final reopenedService = LocalNotificationService(
      preferences: storage,
      demoNotifications: [_notification('different-demo')],
    );
    final loaded = await reopenedService.loadNotifications();

    expect(loaded, hasLength(1));
    expect(loaded.single.id, 'demo');
    expect(loaded.single.isRead, isTrue);
  });

  test('sorts saved notifications newest first', () async {
    final service = LocalNotificationService(
      preferences: _MemoryNotificationPreferences(),
      demoNotifications: const [],
    );
    await service.saveNotifications([
      _notification('older', createdAt: DateTime(2026, 12, 20)),
      _notification('newer', createdAt: DateTime(2026, 12, 24)),
    ]);

    final loaded = await service.loadNotifications();
    expect(loaded.map((item) => item.id), ['newer', 'older']);
  });

  test('counts unread notifications and marks one or all as read', () async {
    final service = LocalNotificationService(
      preferences: _MemoryNotificationPreferences(),
      demoNotifications: const [],
    );
    await service.saveNotifications([
      _notification('first'),
      _notification('second'),
      _notification('read', isRead: true),
    ]);

    expect(await service.getUnreadCount(), 2);
    await service.markAsRead('first');
    expect(await service.getUnreadCount(), 1);

    await service.markAllAsRead();
    expect(await service.getUnreadCount(), 0);
    expect(
      (await service.loadNotifications()).every((item) => item.isRead),
      isTrue,
    );
  });
}
