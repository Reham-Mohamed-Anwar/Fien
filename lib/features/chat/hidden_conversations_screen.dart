import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'chat_provider.dart';
import 'models/conversation_model.dart';

class HiddenConversationsScreen extends ConsumerWidget {
  const HiddenConversationsScreen({super.key});

  String _formatDate(DateTime? date) {
    if (date == null) return '';

    final localDate = date.toLocal();

    return '${localDate.day}/${localDate.month}/${localDate.year}';
  }

  Future<void> _unhideConversation(
    BuildContext context,
    WidgetRef ref,
    ConversationModel conversation,
  ) async {
    final userId = ref.read(currentChatUserIdProvider);

    if (userId == null) return;

    try {
      await ref
          .read(chatRepositoryProvider)
          .unhideConversation(conversation.conversationId, userId);

      ref.invalidate(hiddenConversationsProvider);
      ref.invalidate(conversationsProvider);

      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Conversation restored successfully')),
      );
    } catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not restore conversation: $e')),
      );
    }
  }

  Widget _buildConversationTile(
    BuildContext context,
    WidgetRef ref,
    ConversationModel conversation,
  ) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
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
        'User ${conversation.otherUserId}',
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            conversation.lastMessage ?? 'No messages yet',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          Text(
            _formatDate(conversation.lastMessageAt),
            style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
          ),
        ],
      ),
      trailing: IconButton(
        tooltip: 'Restore conversation',
        icon: const Icon(Icons.unarchive_outlined, color: Colors.blue),
        onPressed: () {
          _unhideConversation(context, ref, conversation);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hiddenAsync = ref.watch(hiddenConversationsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Hidden Conversations',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            icon: const Icon(Icons.refresh),
            onPressed: () {
              ref.invalidate(hiddenConversationsProvider);
            },
          ),
        ],
      ),
      body: hiddenAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.error_outline, color: Colors.red, size: 45),
                const SizedBox(height: 12),
                const Text('Could not load hidden conversations'),
                const SizedBox(height: 8),
                Text(error.toString(), textAlign: TextAlign.center),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {
                    ref.invalidate(hiddenConversationsProvider);
                  },
                  child: const Text('Try again'),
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
                children: const [
                  SizedBox(height: 150),
                  Icon(Icons.archive_outlined, size: 65, color: Colors.grey),
                  SizedBox(height: 16),
                  Center(
                    child: Text(
                      'No hidden conversations',
                      style: TextStyle(fontSize: 16, color: Colors.grey),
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
