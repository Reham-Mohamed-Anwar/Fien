import '../../../core/network/api_client.dart';
import '../models/conversation_model.dart';
import '../models/message_model.dart';

class ChatRepository {
  final ApiClient _api;

  ChatRepository(this._api);

  Future<List<ConversationModel>> getConversations() async {
    final result = await _api.getList('/api/chat/conversations');

    return result
        .map((item) => ConversationModel.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<List<ConversationModel>> getHiddenConversations() async {
    final result = await _api.getList('/api/chat/hidden-conversations');

    return result
        .map((item) => ConversationModel.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<ConversationModel> getConversation(int conversationId) async =>
      ConversationModel.fromJson(
        await _api.get('/api/chat/conversations/$conversationId'),
      );

  Future<List<MessageModel>> getMessages(int conversationId) async {
    final result = await _api.getList(
      '/api/chat/conversations/$conversationId/messages',
    );

    return result
        .map((item) => MessageModel.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<int> createConversation(int targetUserId) async {
    final result = await _api.post(
      '/api/chat/conversations/with/$targetUserId',
    );

    return (result['id'] as num).toInt();
  }

  Future<MessageModel> sendMessage({
    required int conversationId,
    required String content,
  }) async {
    final result = await _api.post(
      '/api/chat/messages',
      body: {
        'conversationId': conversationId,
        'content': content,
      },
    );

    return MessageModel.fromJson(result);
  }

  Future<void> updateLastSeen(int conversationId) async {
    await _api.postVoid(
      '/api/chat/conversations/$conversationId/last-seen',
    );
  }

  Future<int> getUnreadCount(int conversationId) async {
    return _api.getInt(
      '/api/chat/conversations/$conversationId/unread-count',
    );
  }

  Future<MessageModel> editMessage({
    required int messageId,
    required String content,
  }) async {
    final result = await _api.put(
      '/api/chat/messages/$messageId',
      body: {'content': content},
    );

    return MessageModel.fromJson(result);
  }

  Future<void> deleteMessage(int messageId) async {
    await _api.delete('/api/chat/messages/$messageId');
  }

  Future<void> hideConversation(int conversationId) async {
    await _api.postVoid(
      '/api/chat/conversations/$conversationId/hide',
    );
  }

  Future<void> unhideConversation(int conversationId) async {
    await _api.postVoid(
      '/api/chat/conversations/$conversationId/unhide',
    );
  }

  Future<void> deleteConversation(int conversationId) async {
    await _api.delete('/api/chat/conversations/$conversationId');
  }
}
