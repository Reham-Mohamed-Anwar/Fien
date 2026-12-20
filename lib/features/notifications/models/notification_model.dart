enum NotificationType {
  aiMatch,
  newMessage,
  general;

  static NotificationType fromJson(String value) {
    switch (value) {
      case 'AI_MATCH':
        return NotificationType.aiMatch;
      case 'NEW_MESSAGE':
        return NotificationType.newMessage;
      case 'GENERAL':
        return NotificationType.general;
      default:
        throw FormatException('Unknown notification type: $value');
    }
  }

  String toJson() {
    switch (this) {
      case NotificationType.aiMatch:
        return 'AI_MATCH';
      case NotificationType.newMessage:
        return 'NEW_MESSAGE';
      case NotificationType.general:
        return 'GENERAL';
    }
  }
}

class NotificationModel {
  final int id;
  final int recipientUserId;
  final int? postId;
  final int? matchId;
  final NotificationType type;
  final String content;
  final bool read;
  final DateTime? createdAt;

  const NotificationModel({
    required this.id,
    required this.recipientUserId,
    this.postId,
    this.matchId,
    required this.type,
    required this.content,
    required this.read,
    this.createdAt,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      id: (json['id'] as num).toInt(),
      recipientUserId: (json['recipientUserId'] as num).toInt(),
      postId: (json['postId'] as num?)?.toInt(),
      matchId: (json['matchId'] as num?)?.toInt(),
      type: NotificationType.fromJson(json['type'] as String),
      content: json['content'] as String,
      read: json['read'] as bool,
      createdAt: json['createdAt'] == null
          ? null
          : DateTime.parse(json['createdAt'] as String),
    );
  }
}