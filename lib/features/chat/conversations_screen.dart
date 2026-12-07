
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../l10n/app_localizations.dart';
import 'chat_provider.dart';
import 'models/conversation_model.dart';

class ConversationsScreen extends ConsumerWidget {
  const ConversationsScreen({super.key});

  String _formatDate(DateTime? date) {
    if (date == null) return '';

    final now = DateTime.now();
    final localDate = date.toLocal();

    if (localDate.year == now.year &&
        localDate.month == now.month &&
        localDate.day == now.day) {
      return '${localDate.hour.toString().padLeft(2, '0')}:'
          '${localDate.minute.toString().padLeft(2, '0')}';
    }

    return '${localDate.day}/${localDate.month}/${localDate.year}';
  }

  String _getLastMessagePreview(
    ConversationModel conversation,
    AppLocalizations l10n,
  ) {
    final message = conversation.lastMessage;

    if (message == null || message.isEmpty) {
      return l10n.noMessagesYet;
    }

    if (message.trim() == 'This message was deleted') {
      return l10n.deletedMessageLabel;
    }

    return message;
  }

  Future<void> _hideConversation(
    BuildContext context,
    WidgetRef ref,
    ConversationModel conversation,
  ) async {
    final userId = ref.read(currentChatUserIdProvider);
    if (userId == null) return;

    final l10n = AppLocalizations.of(context)!;

    try {
      await ref
          .read(chatRepositoryProvider)
          .hideConversation(conversation.conversationId, userId);

      ref.invalidate(conversationsProvider);
      ref.invalidate(hiddenConversationsProvider);

      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.conversationHiddenSuccess)),
      );
    } catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.couldNotHideConversation(e.toString())),
        ),
      );
    }
  }

  Future<void> _deleteConversation(
    BuildContext context,
    WidgetRef ref,
    ConversationModel conversation,
  ) async {
    final l10n = AppLocalizations.of(context)!;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(l10n.deleteConversationTitle),
          content: Text(l10n.confirmDeleteConversation),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: Text(l10n.cancelAction),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: Text(
                l10n.deleteAction,
                style: const TextStyle(color: Colors.red),
              ),
            ),
          ],
        );
      },
    );

    if (confirmed != true) return;

    final userId = ref.read(currentChatUserIdProvider);
    if (userId == null) return;

    try {
      await ref
          .read(chatRepositoryProvider)
          .deleteConversation(conversation.conversationId, userId);

      ref.invalidate(conversationsProvider);
      ref.invalidate(hiddenConversationsProvider);

      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.conversationDeletedSuccess)),
      );
    } catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.couldNotDeleteConversation(e.toString())),
        ),
      );
    }
  }

  void _showConversationOptions(
    BuildContext context,
    WidgetRef ref,
    ConversationModel conversation,
  ) {
    final l10n = AppLocalizations.of(context)!;

    showModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) {
        return SafeArea(
          child: Wrap(
            children: [
              ListTile(
                leading: const Icon(Icons.archive_outlined),
                title: Text(l10n.hideConversation),
                onTap: () {
                  Navigator.pop(sheetContext);
                  _hideConversation(context, ref, conversation);
                },
              ),
              ListTile(
                leading: const Icon(
                  Icons.delete_outline,
                  color: Colors.red,
                ),
                title: Text(
                  l10n.deleteConversation,
                  style: const TextStyle(color: Colors.red),
                ),
                onTap: () {
                  Navigator.pop(sheetContext);
                  _deleteConversation(context, ref, conversation);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildConversationTile(
    BuildContext context,
    WidgetRef ref,
    ConversationModel conversation,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final hasUnread = conversation.unreadCount > 0;

    return ListTile(
      contentPadding: const EdgeInsetsDirectional.fromSTEB(
        16,
        8,
        16,
        8,
      ),
      leading: CircleAvatar(
        radius: 27,
        backgroundColor: Colors.blue.shade100,
        child: Text(
          conversation.otherUserId.toString(),
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.blue,
          ),
        ),
      ),
      title: Text(
        l10n.userLabel(conversation.otherUserId),
        textAlign: TextAlign.start,
        style: TextStyle(
          fontWeight: hasUnread ? FontWeight.bold : FontWeight.w600,
        ),
      ),
      subtitle: Text(
        _getLastMessagePreview(conversation, l10n),
        textAlign: TextAlign.start,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: hasUnread ? Colors.black87 : Colors.grey.shade600,
          fontWeight: hasUnread ? FontWeight.w600 : FontWeight.normal,
        ),
      ),
      trailing: SizedBox(
        width: 115,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Directionality(
                    textDirection: TextDirection.ltr,
                    child: Text(
                      _formatDate(conversation.lastMessageAt),
                      textAlign: TextAlign.end,
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  if (hasUnread)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 3,
                      ),
                      decoration: const BoxDecoration(
                        color: Colors.blue,
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        conversation.unreadCount > 99
                            ? '99+'
                            : conversation.unreadCount.toString(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            IconButton(
              tooltip: l10n.conversationOptionsTooltip,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(
                minWidth: 36,
                minHeight: 40,
              ),
              icon: const Icon(Icons.more_vert),
              onPressed: () {
                _showConversationOptions(context, ref, conversation);
              },
            ),
          ],
        ),
      ),
      onTap: () {
        context.push(
          '/chat/${conversation.conversationId}/${conversation.otherUserId}',
        );
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final conversationsAsync = ref.watch(conversationsProvider);
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          l10n.messagesTitle,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: false,
        actions: [
          IconButton(
            tooltip: l10n.hiddenConversationsTooltip,
            icon: const Icon(Icons.archive_outlined),
            onPressed: () {
              context.push('/chat/hidden');
            },
          ),
          IconButton(
            tooltip: l10n.messagesRefreshTooltip,
            icon: const Icon(Icons.refresh),
            onPressed: () {
              ref.invalidate(conversationsProvider);
            },
          ),
        ],
      ),
      body: conversationsAsync.when(
        loading: () => const Center(
          child: CircularProgressIndicator(),
        ),
        error: (error, stackTrace) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.error_outline,
                  color: Colors.red,
                  size: 45,
                ),
                const SizedBox(height: 12),
                Text(
                  l10n.couldNotLoadConversations,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(
                  error.toString(),
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 12),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {
                    ref.invalidate(conversationsProvider);
                  },
                  child: Text(l10n.tryAgain),
                ),
              ],
            ),
          ),
        ),
        data: (conversations) {
          if (conversations.isEmpty) {
            return RefreshIndicator(
              onRefresh: () async {
                ref.invalidate(conversationsProvider);
                await ref.read(conversationsProvider.future);
              },
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: [
                  const SizedBox(height: 150),
                  const Icon(
                    Icons.chat_bubble_outline,
                    size: 65,
                    color: Colors.grey,
                  ),
                  const SizedBox(height: 16),
                  Center(
                    child: Text(
                      l10n.noConversationsYet,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 16,
                        color: Colors.grey,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(conversationsProvider);
              await ref.read(conversationsProvider.future);
            },
            child: ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              itemCount: conversations.length,
              separatorBuilder: (context, index) =>
                  const Divider(height: 1, indent: 75),
              itemBuilder: (context, index) {
                return _buildConversationTile(
                  context,
                  ref,
                  conversations[index],
                );
              },
            ),
          );
        },
      ),
    );
  }
}
