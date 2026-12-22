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

// Conversations list - auto refresh every 5 seconds.
final conversationsProvider = FutureProvider<List<ConversationModel>>((
  ref,
) async {
  final userId = ref.watch(currentChatUserIdProvider);

  if (userId == null) return [];

  final repository = ref.watch(chatRepositoryProvider);

  final refreshTimer = Timer.periodic(const Duration(seconds: 5), (_) {
    ref.invalidateSelf();
  });

  ref.onDispose(refreshTimer.cancel);

  return repository.getConversations();
});

// Hidden conversations
final hiddenConversationsProvider = FutureProvider<List<ConversationModel>>((
  ref,
) async {
  final userId = ref.watch(currentChatUserIdProvider);

  if (userId == null) return [];

  final repository = ref.watch(chatRepositoryProvider);

  return repository.getHiddenConversations();
});

// Messages for a conversation
final conversationMessagesProvider =
    FutureProvider.family<List<MessageModel>, int>((ref, conversationId) async {
      final userId = ref.watch(currentChatUserIdProvider);

      if (userId == null) return [];

      final repository = ref.watch(chatRepositoryProvider);

      return repository.getMessages(conversationId);
    });
