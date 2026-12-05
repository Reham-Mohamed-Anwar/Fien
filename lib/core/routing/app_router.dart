import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../shared/providers/user_provider.dart';
import '../../features/posts/posts_screen.dart';
import '../../features/notifications/notifications_screen.dart';
import '../../features/notifications/notifications_provider.dart';
import '../../features/chat/conversations_screen.dart';
import '../../features/chat/chat_details_screen.dart';
import '../../features/chat/hidden_conversations_screen.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: '/login',
  routes: [
    GoRoute(
      path: '/login',
      builder: (context, state) => const PlaceholderScreen(title: 'Login'),
    ),
    GoRoute(
      path: '/home',
      builder: (context, state) => const PlaceholderScreen(title: 'Home'),
    ),
    GoRoute(
      path: '/profile',
      builder: (context, state) => const PlaceholderScreen(title: 'Profile'),
    ),
    GoRoute(
      path: '/notifications',
      builder: (context, state) => const NotificationsScreen(),
    ),

    // Conversations list
    GoRoute(
      path: '/chat',
      builder: (context, state) => const ConversationsScreen(),
    ),

    // Hidden conversations
    GoRoute(
      path: '/chat/hidden',
      builder: (context, state) => const HiddenConversationsScreen(),
    ),

    // Individual conversation
    GoRoute(
      path: '/chat/:conversationId/:otherUserId',
      builder: (context, state) {
        final conversationId = int.parse(
          state.pathParameters['conversationId']!,
        );

        final otherUserId = int.parse(state.pathParameters['otherUserId']!);

        return ChatDetailsScreen(
          conversationId: conversationId,
          otherUserId: otherUserId,
        );
      },
    ),

    GoRoute(path: '/posts', builder: (context, state) => const PostsScreen()),
  ],
);

class PlaceholderScreen extends ConsumerWidget {
  final String title;

  const PlaceholderScreen({super.key, required this.title});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userName = ref.watch(userNameProvider);

    final unreadCount = title == 'Home'
        ? ref.watch(unreadNotificationsCountProvider)
        : 0;

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: [
          if (title == 'Home')
            IconButton(
              tooltip: 'Notifications',
              onPressed: () {
                context.go('/notifications');
              },
              icon: Stack(
                clipBehavior: Clip.none,
                children: [
                  const Icon(Icons.notifications_outlined, size: 28),
                  if (unreadCount > 0)
                    Positioned(
                      right: -7,
                      top: -7,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        constraints: const BoxConstraints(
                          minWidth: 18,
                          minHeight: 18,
                        ),
                        decoration: const BoxDecoration(
                          color: Colors.red,
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          unreadCount > 99 ? '99+' : unreadCount.toString(),
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
        ],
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
                context.go('/home');
              },
              child: const Text('Go to Home'),
            ),
            ElevatedButton(
              onPressed: () {
                context.go('/notifications');
              },
              child: const Text('Notifications'),
            ),
            ElevatedButton(
              onPressed: () {
                context.go('/chat');
              },
              child: const Text('Open Chat'),
            ),
          ],
        ),
      ),
    );
  }
}
