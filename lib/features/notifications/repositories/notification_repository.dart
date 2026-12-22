import '../../../core/network/api_client.dart';
import '../models/notification_model.dart';

class NotificationRepository {
  final ApiClient _apiClient;

  NotificationRepository(this._apiClient);

  // Get all notifications for a user.
  Future<List<NotificationModel>> getNotifications(int userId) async {
    final response = await _apiClient.getList('/api/notifications/$userId');

    return response
        .map((json) => NotificationModel.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  // Mark a notification as read.
  Future<NotificationModel> markAsRead({
    required int notificationId,
    required int userId,
  }) async {
    final response = await _apiClient.patch(
      '/api/notifications/$notificationId/read?userId=$userId',
    );

    return NotificationModel.fromJson(response);
  }

  // Submit a response to an AI match.
  Future<Map<String, dynamic>> respondToMatch({
    required int matchId,
    required String response,
  }) async {
    if (response != 'CONFIRMED' && response != 'REJECTED') {
      throw ArgumentError(
        'Response must be CONFIRMED or REJECTED.',
      );
    }

    return _apiClient.post(
      '/api/matches/$matchId/respond',
      body: {
        'response': response,
      },
    );
  }
}