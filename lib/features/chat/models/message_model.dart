class MessageModel {
  final int id;
  final int conversationId;
  final int senderId;
  final String content;
  final DateTime? sentAt;
  final DateTime? editedAt;
  final DateTime? deletedAt;

  /// When the message reached the other user's app, and when they opened it.
  final DateTime? deliveredAt;
  final DateTime? seenAt;

  const MessageModel({
    required this.id,
    required this.conversationId,
    required this.senderId,
    required this.content,
    this.sentAt,
    this.editedAt,
    this.deletedAt,
    this.deliveredAt,
    this.seenAt,
  });

  factory MessageModel.fromJson(Map<String, dynamic> json) {
    return MessageModel(
      id: (json['id'] as num).toInt(),
      conversationId: (json['conversationId'] as num).toInt(),
      senderId: (json['senderId'] as num).toInt(),
      content: json['content'] as String? ?? '',
      sentAt: json['sentAt'] == null
          ? null
          : DateTime.tryParse(json['sentAt'].toString()),
      editedAt: json['editedAt'] == null
          ? null
          : DateTime.tryParse(json['editedAt'].toString()),
      deletedAt: json['deletedAt'] == null
          ? null
          : DateTime.tryParse(json['deletedAt'].toString()),
      deliveredAt: DateTime.tryParse('${json['deliveredAt']}'),
      seenAt: DateTime.tryParse('${json['seenAt']}'),
    );
  }

  bool get isDeleted => deletedAt != null;
  bool get isEdited => editedAt != null;
}
