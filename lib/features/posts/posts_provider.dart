
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers/api_client_provider.dart';
import 'models/post_model.dart';

final postsProvider = FutureProvider<List<PostModel>>((ref) async {
  final api = ref.watch(apiClientProvider);

  final response = await api.getList('/api/posts');

  return response
      .map(
        (post) => PostModel.fromJson(
          post as Map<String, dynamic>,
        ),
      )
      .toList();
});
