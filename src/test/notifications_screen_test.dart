import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:src/models/customer_notification.dart';
import 'package:src/screens/notifications_screen.dart';
import 'package:src/services/notification_service.dart';
import 'package:src/widgets/style.dart';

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
  String id,
  String reference,
  DateTime createdAt, {
  bool isRead = false,
}) => CustomerNotification(
  id: id,
  orderReference: reference,
  message: 'Message for $reference',
  type: NotificationType.statusUpdate,
  createdAt: createdAt,
  isRead: isRead,
);

Widget _app(NotificationService service) =>
    MaterialApp(home: NotificationsScreen(service: service));

void main() {
  testWidgets('shows the empty state when there are no notifications', (
    tester,
  ) async {
    final service = LocalNotificationService(
      preferences: _MemoryNotificationPreferences(),
      demoNotifications: const [],
    );
    await service.saveNotifications([]);

    await tester.pumpWidget(_app(service));
    await tester.pumpAndSettle();

    expect(find.text('No notifications yet'), findsOneWidget);
    expect(find.text('0 unread'), findsOneWidget);
  });

  testWidgets(
    'shows newest first with order reference, message and read state',
    (tester) async {
      final service = LocalNotificationService(
        preferences: _MemoryNotificationPreferences(),
        demoNotifications: const [],
      );
      await service.saveNotifications([
        _notification('older', 'JH-101', DateTime(2026, 12, 20), isRead: true),
        _notification('newer', 'JH-102', DateTime(2026, 12, 24)),
      ]);

      await tester.pumpWidget(_app(service));
      await tester.pumpAndSettle();

      expect(find.text('Order JH-102'), findsOneWidget);
      expect(find.text('Message for JH-102'), findsOneWidget);
      expect(find.text('Order JH-101'), findsOneWidget);
      expect(find.text('1 unread'), findsOneWidget);

      final newestTop = tester.getTopLeft(find.text('Order JH-102')).dy;
      final olderTop = tester.getTopLeft(find.text('Order JH-101')).dy;
      expect(newestTop, lessThan(olderTop));

      final unreadCard = tester.widget<Card>(
        find.byKey(const ValueKey('notification-card-newer')),
      );
      final readCard = tester.widget<Card>(
        find.byKey(const ValueKey('notification-card-older')),
      );
      expect(unreadCard.color, pink);
      expect(readCard.color, Colors.white);
    },
  );

  testWidgets('tapping an unread notification marks it read', (tester) async {
    final service = LocalNotificationService(
      preferences: _MemoryNotificationPreferences(),
      demoNotifications: const [],
    );
    await service.saveNotifications([
      _notification('one', 'JH-201', DateTime(2026, 12, 24)),
    ]);

    await tester.pumpWidget(_app(service));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('notification-card-one')));
    await tester.pumpAndSettle();

    expect(find.text('0 unread'), findsOneWidget);
    expect(
      tester
          .widget<Card>(find.byKey(const ValueKey('notification-card-one')))
          .color,
      Colors.white,
    );
  });

  testWidgets('Mark all as read updates all notification cards and count', (
    tester,
  ) async {
    final service = LocalNotificationService(
      preferences: _MemoryNotificationPreferences(),
      demoNotifications: const [],
    );
    await service.saveNotifications([
      _notification('first', 'JH-301', DateTime(2026, 12, 24)),
      _notification('second', 'JH-302', DateTime(2026, 12, 23)),
    ]);

    await tester.pumpWidget(_app(service));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mark all as read'));
    await tester.pumpAndSettle();

    expect(find.text('0 unread'), findsOneWidget);
    for (final id in ['first', 'second']) {
      expect(
        tester
            .widget<Card>(find.byKey(ValueKey('notification-card-$id')))
            .color,
        Colors.white,
      );
    }
  });
}
