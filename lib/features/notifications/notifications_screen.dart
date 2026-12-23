
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../chat/chat_provider.dart';
import '../../l10n/app_localizations.dart';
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

    final userId = ref.read(currentChatUserIdProvider);

    if (userId == null) return;

    try {
      await ref.read(notificationRepositoryProvider).markAsRead(
            notificationId: notification.id,
            userId: userId,
          );

      ref.invalidate(notificationsProvider);
    } catch (e) {
      if (!mounted) return;

      final l10n = AppLocalizations.of(context)!;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            l10n.failedUpdateNotification(e.toString()),
          ),
        ),
      );
    }
  }

  void _openNotification(NotificationModel notification) {
    _markAsRead(notification);

    if (notification.type == NotificationType.newMessage) {
      final conversationId = notification.conversationId;

      // Old notifications do not know their conversation.
      if (conversationId == null) {
        context.go('/chat');
      } else {
        context.push('/chat/$conversationId');
      }
      return;
    }

    final postId = notification.postId;
    final matchId = notification.matchId;

    // Handover updates, and old match notifications without a post.
    if (matchId != null &&
        (postId == null || notification.type == NotificationType.general)) {
      context.push('/matches/$matchId');
      return;
    }

    if (notification.type != NotificationType.aiMatch) return;

    // The database clears the reference when the post is deleted.
    if (postId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context)!.postUnavailable),
        ),
      );
      return;
    }

    context.push(
      matchId == null ? '/posts/$postId' : '/posts/$postId?matchId=$matchId',
    );
  }

  @override
  Widget build(BuildContext context) {
    final notificationsAsync = ref.watch(notificationsProvider);
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.notificationsTitle),
        actions: [
          IconButton(
            tooltip: l10n.tryAgain,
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
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.error_outline, size: 48),
                const SizedBox(height: 12),
                Text(
                  l10n.couldNotLoadNotifications,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: _refresh,
                  child: Text(l10n.tryAgain),
                ),
              ],
            ),
          ),
        ),
        data: (notifications) {
          if (notifications.isEmpty) {
            return RefreshIndicator(
              onRefresh: _refresh,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: [
                  const SizedBox(height: 150),
                  const Icon(
                    Icons.notifications_none,
                    size: 64,
                    color: Colors.grey,
                  ),
                  const SizedBox(height: 16),
                  Center(
                    child: Text(
                      l10n.noNotificationsYet,
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ),
            );
          }

          final unreadCount =
              notifications.where((item) => !item.read).length;

          return RefreshIndicator(
            onRefresh: _refresh,
            child: ListView(
              padding: const EdgeInsetsDirectional.fromSTEB(
                16,
                16,
                16,
                16,
              ),
              children: [
                if (unreadCount > 0)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(bottom: 12),
                    child: Text(
                      l10n.unreadNotifications(unreadCount),
                      textAlign: TextAlign.start,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ),
                ...notifications.map((notification) {
                  return _NotificationTile(
                    notification: notification,
                    onTap: () => _openNotification(notification),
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

  String _getNotificationContent(AppLocalizations l10n) {
    switch (notification.type) {
      case NotificationType.newMessage:
        return l10n.newMessageNotification;

      case NotificationType.aiMatch:
        return l10n.aiMatchNotification;

      case NotificationType.general:
        return notification.content;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final date = notification.createdAt?.toLocal();

    final dateText = date == null
        ? null
        : '${date.day.toString().padLeft(2, '0')}/'
            '${date.month.toString().padLeft(2, '0')}/'
            '${date.year} • '
            '${date.hour.toString().padLeft(2, '0')}:'
            '${date.minute.toString().padLeft(2, '0')}';

    return Card(
      margin: const EdgeInsetsDirectional.only(bottom: 10),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsetsDirectional.fromSTEB(
          16,
          8,
          16,
          8,
        ),
        leading: CircleAvatar(
          child: Icon(notificationIcon),
        ),
        title: Text(
          _getNotificationContent(l10n),
          textAlign: TextAlign.start,
          style: TextStyle(
            fontWeight: notification.read
                ? FontWeight.normal
                : FontWeight.bold,
          ),
        ),
        subtitle: dateText == null
            ? null
            : Directionality(
                textDirection: TextDirection.ltr,
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(dateText),
                ),
              ),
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
