import '../posts/models/post_model.dart';

/// What the server allows the signed-in user to do with a match right now.
enum MatchAction {
  respondToMatch('RESPOND_TO_MATCH'),
  requestHandover('REQUEST_HANDOVER'),
  confirmReceipt('CONFIRM_RECEIPT'),
  rejectHandover('REJECT_HANDOVER');

  final String code;

  const MatchAction(this.code);
}

/// A match between a Lost and a Found post, as seen by one of the two owners.
class MatchModel {
  final int id;
  final String status;
  final PostModel lostPost;
  final PostModel foundPost;

  /// Whether the signed-in user is the one who found the item.
  final bool isFinder;
  final int otherUserId;
  final String otherUserName;
  final String? myResponse;
  final String? otherResponse;

  /// The latest handover request, or null when there is none yet.
  final String? handoverStatus;
  final Set<MatchAction> availableActions;

  const MatchModel({
    required this.id,
    required this.status,
    required this.lostPost,
    required this.foundPost,
    required this.isFinder,
    required this.otherUserId,
    required this.otherUserName,
    this.myResponse,
    this.otherResponse,
    this.handoverStatus,
    this.availableActions = const {},
  });

  bool can(MatchAction action) => availableActions.contains(action);

  bool get isConfirmed => status == 'CONFIRMED';
  bool get isClosed => status == 'REJECTED';
  bool get isHandoverPending => handoverStatus == 'PENDING';
  bool get isHandoverRejected => handoverStatus == 'CANCELLED';
  bool get isCompleted => handoverStatus == 'COMPLETED';

  PostModel get myPost => isFinder ? foundPost : lostPost;

  factory MatchModel.fromJson(Map<String, dynamic> json) {
    final actions = json['availableActions'] as List<dynamic>? ?? const [];

    return MatchModel(
      id: (json['matchId'] as num).toInt(),
      status: json['status'] as String,
      lostPost: PostModel.fromJson(json['lostPost'] as Map<String, dynamic>),
      foundPost: PostModel.fromJson(json['foundPost'] as Map<String, dynamic>),
      isFinder: json['finder'] as bool,
      otherUserId: (json['otherUserId'] as num).toInt(),
      otherUserName: json['otherUserName'] as String? ?? '',
      myResponse: json['myResponse'] as String?,
      otherResponse: json['otherResponse'] as String?,
      handoverStatus: json['handoverStatus'] as String?,
      availableActions: MatchAction.values
          .where((action) => actions.contains(action.code))
          .toSet(),
    );
  }
}
