
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/app_localizations.dart';
import 'chat_provider.dart';
import 'models/conversation_model.dart';

class HiddenConversationsScreen extends ConsumerWidget {
  const HiddenConversationsScreen({super.key});

  String _formatDate(DateTime? date) {
    if (date == null) return '';

    final localDate = date.toLocal();

    return '${localDate.day.toString().padLeft(2, '0')}/'
        '${localDate.month.toString().padLeft(2, '0')}/'
        '${localDate.year}';
  }

  Future<void> _unhideConversation(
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
          .unhideConversation(conversation.conversationId, userId);

      ref.invalidate(hiddenConversationsProvider);
      ref.invalidate(conversationsProvider);

      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.conversationRestoredSuccess),
        ),
      );
    } catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            l10n.couldNotRestoreConversation(e.toString()),
          ),
        ),
      );
    }
  }

  Widget _buildConversationTile(
    BuildContext context,
    WidgetRef ref,
    ConversationModel conversation,
  ) {
    final l10n = AppLocalizations.of(context)!;

    return ListTile(
      contentPadding: const EdgeInsetsDirectional.fromSTEB(
        16,
        8,
        16,
        8,
      ),
      leading: CircleAvatar(
        radius: 26,
        backgroundColor: Colors.blue.shade100,
        child: Text(
          conversation.otherUserId.toString(),
          style: const TextStyle(
            color: Colors.blue,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      title: Text(
        l10n.userLabel(conversation.otherUserId),
        textAlign: TextAlign.start,
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            conversation.lastMessage ?? l10n.noMessagesYet,
            textAlign: TextAlign.start,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          Directionality(
            textDirection: TextDirection.ltr,
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                _formatDate(conversation.lastMessageAt),
                style: TextStyle(
                  fontSize: 11,
                  color: Colors.grey.shade600,
                ),
              ),
            ),
          ),
        ],
      ),
      trailing: IconButton(
        tooltip: l10n.restoreConversation,
        icon: const Icon(
          Icons.unarchive_outlined,
          color: Colors.blue,
        ),
        onPressed: () {
          _unhideConversation(context, ref, conversation);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hiddenAsync = ref.watch(hiddenConversationsProvider);
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          l10n.hiddenConversationsTitle,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            tooltip: l10n.messagesRefreshTooltip,
            icon: const Icon(Icons.refresh),
            onPressed: () {
              ref.invalidate(hiddenConversationsProvider);
            },
          ),
        ],
      ),
      body: hiddenAsync.when(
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
                  l10n.couldNotLoadHiddenConversations,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  error.toString(),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {
                    ref.invalidate(hiddenConversationsProvider);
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
                ref.invalidate(hiddenConversationsProvider);
                await ref.read(hiddenConversationsProvider.future);
              },
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: [
                  const SizedBox(height: 150),
                  const Icon(
                    Icons.archive_outlined,
                    size: 65,
                    color: Colors.grey,
                  ),
                  const SizedBox(height: 16),
                  Center(
                    child: Text(
                      l10n.noHiddenConversations,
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
              ref.invalidate(hiddenConversationsProvider);
              await ref.read(hiddenConversationsProvider.future);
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
