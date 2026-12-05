
import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

import '../../core/network/api_client.dart';
import 'models/notification_model.dart';
import 'repositories/notification_repository.dart';

final fienApiClientProvider = Provider<ApiClient>((ref) {
  final api = ApiClient(baseUrl: ApiClient.fienBaseUrl);
  ref.onDispose(api.dispose);
  return api;
});

final notificationRepositoryProvider =
    Provider<NotificationRepository>((ref) {
  final api = ref.watch(fienApiClientProvider);
  return NotificationRepository(api);
});

final currentNotificationUserIdProvider =
    StateProvider<int?>((ref) => 1);

final notificationsProvider =
    FutureProvider<List<NotificationModel>>((ref) async {
  final userId = ref.watch(currentNotificationUserIdProvider);

  if (userId == null) return [];

  final repository = ref.watch(notificationRepositoryProvider);

  // Refresh notifications automatically every 15 seconds.
  final timer = Timer.periodic(
    const Duration(seconds: 15),
    (_) {
      ref.invalidateSelf();
    },
  );

  ref.onDispose(timer.cancel);

  return repository.getNotifications(userId);
});

// Count unread notifications.
final unreadNotificationsCountProvider = Provider<int>((ref) {
  final notifications = ref.watch(notificationsProvider);

  return notifications.maybeWhen(
    data: (items) => items.where((item) => !item.read).length,
    orElse: () => 0,
  );
});
