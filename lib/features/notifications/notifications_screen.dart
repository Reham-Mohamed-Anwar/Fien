import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'models/notification_model.dart';
import 'notifications_provider.dart';

class NotificationsScreen extends ConsumerStatefulWidget {
  const NotificationsScreen({super.key});

  @override
  ConsumerState<NotificationsScreen> createState() =>
      _NotificationsScreenState();
}

class _NotificationsScreenState
    extends ConsumerState<NotificationsScreen> {

  @override
  void initState() {
    super.initState();

    // TEMPORARY TEST USER ID.
    // Replace with authenticated user ID later.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      if (ref.read(currentNotificationUserIdProvider) == null) {
        ref.read(currentNotificationUserIdProvider.notifier).state = 1;
      }
    });
  }

  Future<void> _refresh() async {
    ref.invalidate(notificationsProvider);

    try {
      await ref.read(notificationsProvider.future);
    } catch (_) {
      // Error is displayed by the provider.
    }
  }

  Future<void> _markAsRead(NotificationModel notification) async {
    if (notification.read) return;

    final userId = ref.read(currentNotificationUserIdProvider);

    if (userId == null) return;

    try {
      await ref.read(notificationRepositoryProvider).markAsRead(
        notificationId: notification.id,
        userId: userId,
      );

      ref.invalidate(notificationsProvider);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to update notification: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final notificationsAsync = ref.watch(notificationsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          IconButton(
            onPressed: _refresh,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: notificationsAsync.when(
        loading: () => const Center(
          child: CircularProgressIndicator(),
        ),
        error: (error, stack) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, size: 48),
              const SizedBox(height: 12),
              const Text('Could not load notifications'),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: _refresh,
                child: const Text('Try Again'),
              ),
            ],
          ),
        ),
        data: (notifications) {
          if (notifications.isEmpty) {
            return RefreshIndicator(
              onRefresh: _refresh,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: const [
                  SizedBox(height: 150),
                  Icon(
                    Icons.notifications_none,
                    size: 64,
                    color: Colors.grey,
                  ),
                  SizedBox(height: 16),
                  Center(child: Text('No notifications yet')),
                ],
              ),
            );
          }

          final unreadCount =
              notifications.where((item) => !item.read).length;

          return RefreshIndicator(
            onRefresh: _refresh,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (unreadCount > 0)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Text(
                      '$unreadCount unread notifications',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ...notifications.map((notification) {
                  return _NotificationTile(
                    notification: notification,
                    onTap: () => _markAsRead(notification),
                  );
                }),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  final NotificationModel notification;
  final VoidCallback onTap;

  const _NotificationTile({
    required this.notification,
    required this.onTap,
  });

  IconData get notificationIcon {
    switch (notification.type) {
      case NotificationType.aiMatch:
        return Icons.auto_awesome;
      case NotificationType.newMessage:
        return Icons.chat_bubble_outline;
      case NotificationType.general:
        return Icons.notifications_none;
    }
  }

  @override
  Widget build(BuildContext context) {
    final date = notification.createdAt?.toLocal();

    final dateText = date == null
        ? null
        : '${date.day.toString().padLeft(2, '0')}/'
          '${date.month.toString().padLeft(2, '0')}/'
          '${date.year} • '
          '${date.hour.toString().padLeft(2, '0')}:'
          '${date.minute.toString().padLeft(2, '0')}';

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          child: Icon(notificationIcon),
        ),
        title: Text(
          notification.content,
          style: TextStyle(
            fontWeight: notification.read
                ? FontWeight.normal
                : FontWeight.bold,
          ),
        ),
        subtitle: dateText == null ? null : Text(dateText),
        trailing: notification.read
            ? null
            : const Icon(
                Icons.circle,
                size: 10,
                color: Colors.blue,
              ),
      ),
    );
  }
}
