import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

import '../../core/network/api_client.dart';
import '../../core/providers/api_client_provider.dart';
import 'models/conversation_model.dart';
import 'models/message_model.dart';
import 'repositories/chat_repository.dart';

// Current authenticated user ID (used by the UI).
final currentChatUserIdProvider = StateProvider<int?>((ref) => null);

// API Client
final chatApiClientProvider = Provider<ApiClient>(
  (ref) => ref.watch(apiClientProvider),
);

// Repository
final chatRepositoryProvider = Provider<ChatRepository>((ref) {
  return ChatRepository(ref.watch(chatApiClientProvider));
});

// Conversations list - one shared poll for the list and the unread badge.
// Riverpod pauses it while no visible widget is listening.
final conversationsProvider = FutureProvider<List<ConversationModel>>((
  ref,
) async {
  final userId = ref.watch(currentChatUserIdProvider);

  if (userId == null) return [];

  final repository = ref.watch(chatRepositoryProvider);

  final refreshTimer = Timer.periodic(const Duration(seconds: 10), (_) {
    ref.invalidateSelf();
  });

  ref.onDispose(refreshTimer.cancel);

  return repository.getConversations();
});

// Unread messages across all visible conversations, taken from the list above
// so the badge needs no request of its own. Widgets select this directly: a
// separate provider would be refreshed while another screen is building.
int countUnreadMessages(AsyncValue<List<ConversationModel>> conversations) {
  return (conversations.value ?? const []).fold(
    0,
    (sum, conversation) => sum + conversation.unreadCount,
  );
}

// Hidden conversations
final hiddenConversationsProvider = FutureProvider<List<ConversationModel>>((
  ref,
) async {
  final userId = ref.watch(currentChatUserIdProvider);

  if (userId == null) return [];

  final repository = ref.watch(chatRepositoryProvider);

  return repository.getHiddenConversations();
});

// One conversation, or null when it was deleted or belongs to other users.
final conversationProvider = FutureProvider.autoDispose
    .family<ConversationModel?, int>((ref, conversationId) async {
      if (ref.watch(currentChatUserIdProvider) == null) return null;

      try {
        return await ref
            .watch(chatRepositoryProvider)
            .getConversation(conversationId);
      } on ApiException catch (e) {
        if (const [400, 403, 404].contains(e.statusCode)) return null;
        rethrow;
      }
    });

// Messages for a conversation
final conversationMessagesProvider =
    FutureProvider.family<List<MessageModel>, int>((ref, conversationId) async {
      final userId = ref.watch(currentChatUserIdProvider);

      if (userId == null) return [];

      final repository = ref.watch(chatRepositoryProvider);

      return repository.getMessages(conversationId);
    });
