import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

import '../../core/network/api_client.dart';
import '../../core/providers/api_client_provider.dart';
import '../chat/chat_provider.dart';
import 'models/post_model.dart';

final postsProvider = FutureProvider<List<PostModel>>((ref) async {
  final api = ref.watch(apiClientProvider);

  final response = await api.getList('/api/posts');

  return response
      .map((post) => PostModel.fromJson(post as Map<String, dynamic>))
      .toList();
});

/// A single post, or null when it was deleted or is no longer public.
final postDetailsProvider = FutureProvider.autoDispose.family<PostModel?, int>((
  ref,
  postId,
) async {
  final api = ref.watch(apiClientProvider);

  try {
    return PostModel.fromJson(await api.get('/api/posts/$postId'));
  } on ApiException catch (e) {
    if (e.statusCode == 404) return null;
    rethrow;
  }
});

/// Whether the signed-in user likes the post. The answer belongs to one user,
/// so it is loaded again whenever a different account signs in.
final postLikeStatusProvider = FutureProvider.family<bool, int>((
  ref,
  postId,
) async {
  if (ref.watch(currentChatUserIdProvider) == null) return false;

  final api = ref.watch(apiClientProvider);
  final response = await api.get('/api/posts/$postId/like/status');
  return response['liked'] as bool? ?? false;
});

final postLikesCountProvider = FutureProvider.family<int, int>((
  ref,
  postId,
) async {
  if (ref.watch(currentChatUserIdProvider) == null) return 0;

  final api = ref.watch(apiClientProvider);
  final response = await api.get('/api/posts/$postId/like/count');
  return (response['likesCount'] as num?)?.toInt() ?? 0;
});

final likeActionLoadingProvider = StateProvider.family<bool, int>(
  (ref, postId) => false,
);

/// Posts created by the currently authenticated user.
final myPostsProvider = FutureProvider<List<PostModel>>((ref) async {
  if (ref.watch(currentChatUserIdProvider) == null) return [];

  final api = ref.watch(apiClientProvider);
  final response = await api.getList('/api/posts/my-posts');

  return response
      .map((post) => PostModel.fromJson(post as Map<String, dynamic>))
      .toList();
});
