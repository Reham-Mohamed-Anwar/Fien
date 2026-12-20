
class ConversationModel {
  final int conversationId;
  final int otherUserId;
  final String otherUserName;
  final String? lastMessage;
  final DateTime? lastMessageAt;
  final int unreadCount;

  const ConversationModel({
    required this.conversationId,
    required this.otherUserId,
    required this.otherUserName,
    this.lastMessage,
    this.lastMessageAt,
    required this.unreadCount,
  });

  factory ConversationModel.fromJson(Map<String, dynamic> json) {
    return ConversationModel(
      conversationId: (json['conversationId'] as num).toInt(),
      otherUserId: (json['otherUserId'] as num).toInt(),
      otherUserName:
          json['otherUserName'] as String? ?? 'Unknown User',
      lastMessage: json['lastMessage'] as String?,
      lastMessageAt: json['lastMessageAt'] == null
          ? null
          : DateTime.tryParse(json['lastMessageAt'].toString()),
      unreadCount: (json['unreadCount'] as num?)?.toInt() ?? 0,
    );
  }
}
