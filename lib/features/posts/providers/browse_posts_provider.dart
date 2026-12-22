
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/mock_posts.dart';
import '../models/post_model.dart';

class BrowsePostsNotifier extends Notifier<List<PostModel>> {
  @override
  List<PostModel> build() {
    return List<PostModel>.from(mockPosts);
  }

  void addPost(PostModel post) {
    state = [post, ...state];
  }
}

final browsePostsProvider =
    NotifierProvider<BrowsePostsNotifier, List<PostModel>>(
  BrowsePostsNotifier.new,
);
