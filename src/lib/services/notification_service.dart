import 'dart:async';
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/customer_notification.dart';

abstract interface class NotificationService {
  Future<List<CustomerNotification>> loadNotifications();
  Future<int> getUnreadCount();
  Future<void> markAsRead(String notificationId);
  Future<void> markAllAsRead();
  Future<void> addNotification(CustomerNotification notification);
  Future<void> saveNotifications(List<CustomerNotification> notifications);
}

abstract interface class NotificationPreferences {
  Future<String?> getString(String key);
  Future<bool> setString(String key, String value);
}

class SharedPreferencesNotificationPreferences
    implements NotificationPreferences {
  const SharedPreferencesNotificationPreferences(this.preferences);

  final SharedPreferences preferences;

  @override
  Future<String?> getString(String key) async => preferences.getString(key);

  @override
  Future<bool> setString(String key, String value) =>
      preferences.setString(key, value);
}

class LocalNotificationService implements NotificationService {
  LocalNotificationService({
    required this.preferences,
    List<CustomerNotification>? demoNotifications,
  }) : _demoNotifications = demoNotifications ?? _defaultDemoNotifications();

  static const storageKey = 'customer_notifications_v1';

  final NotificationPreferences preferences;
  final List<CustomerNotification> _demoNotifications;
  Future<void> _mutationQueue = Future<void>.value();

  static Future<LocalNotificationService> create() async {
    final preferences = await SharedPreferences.getInstance();
    return LocalNotificationService(
      preferences: SharedPreferencesNotificationPreferences(preferences),
    );
  }

  @override
  Future<List<CustomerNotification>> loadNotifications() =>
      _enqueue(_loadNotifications);

  Future<List<CustomerNotification>> _loadNotifications() async {
    final savedData = await preferences.getString(storageKey);
    if (savedData == null) {
      await _saveNotifications(_demoNotifications);
      return _sort(_demoNotifications);
    }

    final decoded = jsonDecode(savedData);
    if (decoded is! List) {
      throw const FormatException('Saved notifications must be a JSON list.');
    }

    final notifications = decoded
        .map(
          (value) => CustomerNotification.fromJson(
            Map<String, Object?>.from(value as Map),
          ),
        )
        .toList();
    return _sort(notifications);
  }

  @override
  Future<int> getUnreadCount() async => (await loadNotifications())
      .where((notification) => !notification.isRead)
      .length;

  @override
  Future<void> markAsRead(String notificationId) => _enqueue(() async {
    final notifications = await _loadNotifications();
    final index = notifications.indexWhere((item) => item.id == notificationId);
    if (index == -1 || notifications[index].isRead) return;

    notifications[index] = notifications[index].copyWith(isRead: true);
    await _saveNotifications(notifications);
  });

  @override
  Future<void> markAllAsRead() => _enqueue(() async {
    final notifications = await _loadNotifications();
    await _saveNotifications(
      notifications
          .map((notification) => notification.copyWith(isRead: true))
          .toList(),
    );
  });

  @override
  Future<void> addNotification(CustomerNotification notification) =>
      _enqueue(() async {
        final notifications = await _loadNotifications();
        if (notifications.any((saved) => saved.id == notification.id)) return;
        await _saveNotifications([...notifications, notification]);
      });

  @override
  Future<void> saveNotifications(List<CustomerNotification> notifications) =>
      _enqueue(() => _saveNotifications(notifications));

  Future<void> _saveNotifications(
    List<CustomerNotification> notifications,
  ) async {
    final ids = <String>{};
    for (final notification in notifications) {
      if (notification.id.trim().isEmpty || !ids.add(notification.id)) {
        throw ArgumentError('Notification IDs must be non-empty and unique.');
      }
    }

    final json = jsonEncode(
      notifications.map((notification) => notification.toJson()).toList(),
    );
    final saved = await preferences.setString(storageKey, json);
    if (!saved) throw StateError('Notifications could not be saved locally.');
  }

  Future<T> _enqueue<T>(Future<T> Function() operation) {
    final result = _mutationQueue.then<T>((_) => operation());
    _mutationQueue = result.then<void>(
      (_) {},
      onError: (Object _, StackTrace _) {},
    );
    return result;
  }

  List<CustomerNotification> _sort(List<CustomerNotification> notifications) =>
      [...notifications]..sort((a, b) => b.createdAt.compareTo(a.createdAt));

  static List<CustomerNotification> _defaultDemoNotifications() {
    final now = DateTime.now();
    return [
      CustomerNotification(
        id: 'demo-order-018-accepted',
        orderReference: 'JH-018',
        message: 'Your order has been accepted by the bakery.',
        type: NotificationType.orderAccepted,
        createdAt: now.subtract(const Duration(minutes: 18)),
        isDemo: true,
      ),
      CustomerNotification(
        id: 'demo-order-017-status',
        orderReference: 'JH-017',
        message: 'Your order is now being prepared.',
        type: NotificationType.statusUpdate,
        createdAt: now.subtract(const Duration(hours: 2)),
        isRead: true,
        isDemo: true,
      ),
      CustomerNotification(
        id: 'demo-order-016-rejected',
        orderReference: 'JH-016',
        message: 'The bakery could not accept this order. Please contact us.',
        type: NotificationType.orderRejected,
        createdAt: now.subtract(const Duration(days: 1)),
        isDemo: true,
      ),
    ];
  }
}
