import 'package:flutter/material.dart';

import '../models/customer_notification.dart';
import '../services/notification_service.dart';
import '../widgets/style.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({
    super.key,
    required this.service,
    this.showPreviewNotice = false,
    this.nav,
  });

  final NotificationService service;
  final bool showPreviewNotice;
  final Widget? nav;

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  List<CustomerNotification> _notifications = const [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadNotifications();
  }

  Future<void> _loadNotifications() async {
    try {
      final notifications = await widget.service.loadNotifications();
      if (!mounted) return;
      setState(() {
        _notifications = notifications;
        _isLoading = false;
        _error = null;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _error = 'Notifications could not be loaded. Please try again.';
      });
    }
  }

  Future<void> _markRead(CustomerNotification notification) async {
    if (notification.isRead) return;
    await widget.service.markAsRead(notification.id);
    await _loadNotifications();
  }

  Future<void> _markAllAsRead() async {
    await widget.service.markAllAsRead();
    await _loadNotifications();
  }

  int get _unreadCount =>
      _notifications.where((notification) => !notification.isRead).length;

  @override
  Widget build(BuildContext context) {
    final notifications = [..._notifications]
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

    return AppPage(
      title: 'Notifications',
      nav: widget.nav,
      child: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
          ? _ErrorState(message: _error!, onRetry: _loadNotifications)
          : Column(
              children: [
                if (widget.showPreviewNotice) const _PreviewNotice(),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                  child: Row(
                    children: [
                      Expanded(child: _UnreadIndicator(count: _unreadCount)),
                      TextButton(
                        onPressed: _unreadCount == 0 ? null : _markAllAsRead,
                        child: const Text('Mark all as read'),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: notifications.isEmpty
                      ? const _EmptyState()
                      : ListView.builder(
                          padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                          itemCount: notifications.length,
                          itemBuilder: (context, index) {
                            final notification = notifications[index];
                            return _NotificationCard(
                              key: ValueKey('notification-${notification.id}'),
                              notification: notification,
                              onTap: () => _markRead(notification),
                            );
                          },
                        ),
                ),
              ],
            ),
    );
  }
}

class _UnreadIndicator extends StatelessWidget {
  const _UnreadIndicator({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) => Semantics(
    label: '$count unread notifications',
    child: Row(
      children: [
        Icon(Icons.circle, size: 10, color: count == 0 ? muted : rose),
        const SizedBox(width: 7),
        Text(
          count == 1 ? '1 unread' : '$count unread',
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ],
    ),
  );
}

class _NotificationCard extends StatelessWidget {
  const _NotificationCard({
    super.key,
    required this.notification,
    required this.onTap,
  });

  final CustomerNotification notification;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isUnread = !notification.isRead;
    final date = MaterialLocalizations.of(context)
        .formatMediumDate(notification.createdAt);
    final time = TimeOfDay.fromDateTime(notification.createdAt).format(context);

    return Card(
      key: ValueKey('notification-card-${notification.id}'),
      color: isUnread ? pink : Colors.white,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(17),
        side: BorderSide(color: isUnread ? rose.withValues(alpha: 0.35) : line),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(17),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                isUnread ? Icons.notifications_active : Icons.notifications,
                color: isUnread ? rose : muted,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Order ${notification.orderReference}',
                            style: const TextStyle(fontWeight: FontWeight.w800),
                          ),
                        ),
                        if (notification.isDemo) const _DemoBadge(),
                        if (isUnread) ...[
                          const SizedBox(width: 7),
                          const Icon(Icons.circle, size: 9, color: rose),
                        ],
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(notification.message),
                    const SizedBox(height: 8),
                    Text(
                      '$date · $time',
                      style: const TextStyle(fontSize: 11, color: muted),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DemoBadge extends StatelessWidget {
  const _DemoBadge();

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(8),
      border: Border.all(color: line),
    ),
    child: const Text(
      'DEMO',
      style: TextStyle(fontSize: 9, fontWeight: FontWeight.w800, color: rose),
    ),
  );
}

class _PreviewNotice extends StatelessWidget {
  const _PreviewNotice();

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.fromLTRB(20, 0, 20, 10),
    padding: const EdgeInsets.all(10),
    decoration: BoxDecoration(
      color: pink,
      borderRadius: BorderRadius.circular(12),
    ),
    child: const Text(
      'Local preview only · no live order updates are connected.',
      style: TextStyle(fontSize: 11),
    ),
  );
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.notifications_none, size: 42, color: muted),
          const SizedBox(height: 10),
          Text('No notifications yet', style: heading(18)),
          const SizedBox(height: 5),
          const Text(
            'Updates about your orders will appear here.',
            textAlign: TextAlign.center,
            style: TextStyle(color: muted),
          ),
        ],
      ),
    ),
  );
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(message, textAlign: TextAlign.center),
        const SizedBox(height: 8),
        TextButton(onPressed: onRetry, child: const Text('Try again')),
      ],
    ),
  );
}
