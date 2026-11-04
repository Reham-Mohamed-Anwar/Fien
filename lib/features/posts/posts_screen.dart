import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'posts_provider.dart';

class PostsScreen extends ConsumerWidget {
  const PostsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final postAsync = ref.watch(postsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('F!en Posts'),
      ),
      body: postAsync.when(
        loading: () {
          return const Center(
            child: CircularProgressIndicator(),
          );
        },

        error: (error, stackTrace) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text('Something went wrong!'),
                Text(error.toString()),
                ElevatedButton(
                  onPressed: () {
                    ref.invalidate(postsProvider);
                  },
                  child: const Text('Retry'),
                ),
              ],
            ),
          );
        },

        data: (post) {
          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  post['title'],
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                Text(post['body']),
              ],
            ),
          );
        },
      ),
    );
  }
}