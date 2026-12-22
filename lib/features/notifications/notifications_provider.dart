
import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../chat/chat_provider.dart';
import '../../core/network/api_client.dart';
import '../../core/providers/api_client_provider.dart';
import 'models/notification_model.dart';
import 'repositories/notification_repository.dart';

final fienApiClientProvider =
    Provider<ApiClient>((ref) => ref.watch(apiClientProvider));

final notificationRepositoryProvider =
    Provider<NotificationRepository>((ref) {
  final api = ref.watch(fienApiClientProvider);
  return NotificationRepository(api);
});

final notificationsProvider =
    FutureProvider<List<NotificationModel>>((ref) async {
  final userId = ref.watch(currentChatUserIdProvider);

  if (userId == null) return [];

  final repository = ref.watch(notificationRepositoryProvider);

  final timer = Timer.periodic(
    const Duration(seconds: 15),
    (_) => ref.invalidateSelf(),
  );

  ref.onDispose(timer.cancel);

  return repository.getNotifications(userId);
});

final unreadNotificationsCountProvider = Provider<int>((ref) {
  final notifications = ref.watch(notificationsProvider);

  return notifications.maybeWhen(
    data: (items) => items.where((item) => !item.read).length,
    orElse: () => 0,
  );
});
