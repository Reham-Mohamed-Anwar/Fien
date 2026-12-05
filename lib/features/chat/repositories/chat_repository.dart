import '../../../core/network/api_client.dart';
import '../models/conversation_model.dart';
import '../models/message_model.dart';

class ChatRepository {
  final ApiClient _api;

  ChatRepository(this._api);

  // Get active conversations
  Future<List<ConversationModel>> getConversations(int userId) async {
    final result = await _api.getList('/api/chat/conversations?userId=$userId');

    return result
        .map((item) => ConversationModel.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  // Get hidden conversations
  Future<List<ConversationModel>> getHiddenConversations(int userId) async {
    final result = await _api.getList(
      '/api/chat/hidden-conversations?userId=$userId',
    );

    return result
        .map((item) => ConversationModel.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  // Get messages
  Future<List<MessageModel>> getMessages(int conversationId, int userId) async {
    final result = await _api.getList(
      '/api/chat/conversations/$conversationId/messages?userId=$userId',
    );

    return result
        .map((item) => MessageModel.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  // Create conversation
  Future<int> createConversation(int userOneId, int userTwoId) async {
    final result = await _api.post(
      '/api/chat/conversations',
      body: {'userOneId': userOneId, 'userTwoId': userTwoId},
    );

    return (result['id'] as num).toInt();
  }

  // Send message
  Future<MessageModel> sendMessage({
    required int conversationId,
    required int senderId,
    required String content,
  }) async {
    final result = await _api.post(
      '/api/chat/messages',
      body: {
        'conversationId': conversationId,
        'senderId': senderId,
        'content': content,
      },
    );

    return MessageModel.fromJson(result);
  }

  // Update last seen
  Future<void> updateLastSeen(int conversationId, int userId) async {
    await _api.postVoid(
      '/api/chat/conversations/$conversationId/last-seen?userId=$userId',
    );
  }

  // Get unread messages count

  Future<int> getUnreadCount(int conversationId, int userId) async {
    return _api.getInt(
      '/api/chat/conversations/$conversationId/unread-count?userId=$userId',
    );
  }

  // Edit message
  Future<MessageModel> editMessage({
    required int messageId,
    required int senderId,
    required String content,
  }) async {
    final result = await _api.put(
      '/api/chat/messages/$messageId?senderId=$senderId',
      body: {'content': content},
    );

    return MessageModel.fromJson(result);
  }

  // Delete message
  Future<void> deleteMessage(int messageId, int senderId) async {
    await _api.delete('/api/chat/messages/$messageId?senderId=$senderId');
  }

  // Hide conversation
  Future<void> hideConversation(int conversationId, int userId) async {
    await _api.postVoid(
      '/api/chat/conversations/$conversationId/hide?userId=$userId',
    );
  }

  // Unhide conversation
  Future<void> unhideConversation(int conversationId, int userId) async {
    await _api.postVoid(
      '/api/chat/conversations/$conversationId/unhide?userId=$userId',
    );
  }

  // Delete conversation
  Future<void> deleteConversation(int conversationId, int userId) async {
    await _api.delete('/api/chat/conversations/$conversationId?userId=$userId');
  }
}
