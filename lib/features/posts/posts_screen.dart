import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'posts_provider.dart';

class PostsScreen extends ConsumerWidget {
  const PostsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final postsAsync = ref.watch(postsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('F!en Posts'),
      ),
      body: postsAsync.when(
        // Loading State
        loading: () {
          return const Center(
            child: CircularProgressIndicator(),
          );
        },

        // Error State
        error: (error, stackTrace) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text('Something went wrong!'),
                const SizedBox(height: 10),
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

        // Data State + Empty State
        data: (posts) {
          if (posts.isEmpty) {
            return const Center(
              child: Text(
                'No posts found!',
                style: TextStyle(fontSize: 18),
              ),
            );
          }

          return ListView.builder(
            itemCount: posts.length,
            itemBuilder: (context, index) {
              final post = posts[index];

              return Card(
                margin: const EdgeInsets.all(10),
                child: ListTile(
                  title: Text(post['title']),
                  subtitle: Text(post['body']),
                ),
              );
            },
          );
        },
      ),
    );
  }
}