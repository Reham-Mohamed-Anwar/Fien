
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/api_client_provider.dart';
import '../../posts/models/post_model.dart';
import '../models/public_user_profile_model.dart';

final publicUserProfileProvider =
    FutureProvider.family<PublicUserProfile, int>((ref, userId) async {
  final api = ref.watch(apiClientProvider);

  final response = await api.get('/api/users/$userId');

  return PublicUserProfile.fromJson(response);
});

final publicUserPostsProvider =
    FutureProvider.family<List<PostModel>, int>((ref, userId) async {
  final api = ref.watch(apiClientProvider);

  final response = await api.getList('/api/users/$userId/posts');

  return response
      .map(
        (post) => PostModel.fromJson(
          post as Map<String, dynamic>,
        ),
      )
      .toList();
});
