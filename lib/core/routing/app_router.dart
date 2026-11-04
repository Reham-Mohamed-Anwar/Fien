import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../shared/providers/user_provider.dart';
import '../../features/posts/posts_screen.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: '/login',

  routes: [
    GoRoute(
      path: '/login',
      builder: (context, state) => const PlaceholderScreen(
        title: 'Login',
      ),
    ),

    GoRoute(
      path: '/home',
      builder: (context, state) => const PlaceholderScreen(
        title: 'Home',
      ),
    ),

    GoRoute(
      path: '/profile',
      builder: (context, state) => const PlaceholderScreen(
        title: 'Profile',
      ),
    ),

    GoRoute(
      path: '/chat',
      builder: (context, state) => const PlaceholderScreen(
        title: 'Chat',
      ),
    ),

GoRoute(
  path: '/posts',
  builder: (context, state) => const PostsScreen(),
),
  ],
);

class PlaceholderScreen extends ConsumerWidget {
  final String title;

  const PlaceholderScreen({
    super.key,
    required this.title,
  });

  @override
Widget build(BuildContext context, WidgetRef ref) {
  final userName = ref.watch(userNameProvider);

  return Scaffold(
    appBar: AppBar(
      title: Text(title),
    ),
    body: Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text('$title Screen'),
          const SizedBox(height: 20),
          Text('Welcome, $userName'),
const SizedBox(height: 20),

ElevatedButton(
  onPressed: () {
   ref.read(userNameProvider.notifier).toggleName();
  },
  child: const Text('Change Name'),
),
ElevatedButton(
  onPressed: () {
    context.go('/posts');
  },
  child: const Text('Test API'),
),
        ],
      ),
    ),
  );
}
}