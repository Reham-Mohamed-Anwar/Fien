import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/profile/screens/profile_screen.dart';
import '../../features/posts/my_posts_screen.dart';
import '../../features/profile/screens/public_user_profile_screen.dart';

import '../../l10n/app_localizations.dart';
import '../../shared/providers/user_provider.dart';

import '../../features/posts/posts_screen.dart';
import '../../features/posts/screens/post_details_screen.dart';
import '../../features/posts/screens/edit_post_screen.dart';
import '../../features/matches/match_details_screen.dart';
import '../../features/auth/auth_screen.dart';
import '../../features/notifications/notifications_screen.dart';
import '../../features/notifications/notifications_provider.dart';

import '../../features/chat/chat_provider.dart';
import '../../features/chat/conversations_screen.dart';
import '../../features/chat/chat_details_screen.dart';
import '../../features/chat/chat_link_screen.dart';
import '../../features/chat/hidden_conversations_screen.dart';

import '../../features/settings/settings_screen.dart';

import '../../features/home/home_screen.dart';
import '../../features/admin/screens/admin_login_screen.dart';
import '../../features/admin/screens/admin_dashboard_screen.dart';
import '../../features/posts/screens/create_post_screen.dart';
import '../../features/posts/models/post_model.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();

final GoRouter appRouter = GoRouter(
  navigatorKey: _rootNavigatorKey,
  initialLocation: '/login',
  routes: [
    // Login
    GoRoute(path: '/login', builder: (context, state) => const AuthScreen()),

    // Public User Profile
    GoRoute(
      path: '/users/:userId',
      builder: (context, state) {
        final userId = int.parse(state.pathParameters['userId']!);

        return PublicUserProfileScreen(userId: userId);
      },
    ),

    // Post Details
    GoRoute(
      path: '/posts/:postId',
      builder: (context, state) => PostDetailsScreen(
        postId: int.parse(state.pathParameters['postId']!),
        matchId: int.tryParse(state.uri.queryParameters['matchId'] ?? ''),
      ),
      routes: [
        GoRoute(
          path: 'edit',
          builder: (context, state) => EditPostScreen(
            postId: int.parse(state.pathParameters['postId']!),
          ),
        ),
      ],
    ),

    // Match and handover
    GoRoute(
      path: '/matches/:matchId',
      builder: (context, state) => MatchDetailsScreen(
        matchId: int.parse(state.pathParameters['matchId']!),
        fromChat: state.uri.queryParameters['fromChat'] == 'true',
      ),
    ),

    // Admin
    GoRoute(
      path: '/admin/login',
      builder: (context, state) => const AdminLoginScreen(),
    ),

    GoRoute(
      path: '/admin/dashboard',
      builder: (context, state) => const AdminDashboardScreen(),
    ),

    // Main application with Bottom Navigation
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) {
        return MainNavigationScreen(navigationShell: navigationShell);
      },
      branches: [
        // Home
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/home',
              builder: (context, state) => const HomeScreen(),
            ),
          ],
        ),

        // Browse
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/posts',
              builder: (context, state) => const PostsScreen(),
            ),
          ],
        ),

        // Chats
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/chat',
              builder: (context, state) => const ConversationsScreen(),
              routes: [
                GoRoute(
                  path: 'hidden',
                  builder: (context, state) =>
                      const HiddenConversationsScreen(),
                ),
                GoRoute(
                  path: ':conversationId',
                  parentNavigatorKey: _rootNavigatorKey,
                  builder: (context, state) => ChatLinkScreen(
                    conversationId: int.parse(
                      state.pathParameters['conversationId']!,
                    ),
                  ),
                ),
                GoRoute(
                  path: ':conversationId/:otherUserId',
                  // Chats are also opened from screens above the bottom
                  // navigation (public profile, post details). Pushing the
                  // shell a second time from there crashes the navigator.
                  parentNavigatorKey: _rootNavigatorKey,
                  builder: (context, state) {
                    final conversationId = int.parse(
                      state.pathParameters['conversationId']!,
                    );

                    final otherUserId = int.parse(
                      state.pathParameters['otherUserId']!,
                    );

                    return ChatDetailsScreen(
                      conversationId: conversationId,
                      otherUserId: otherUserId,
                    );
                  },
                ),
              ],
            ),
          ],
        ),

        // Private Profile
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/profile',
              builder: (context, state) => const ProfileScreen(),
              routes: [
                GoRoute(
                  path: 'my-posts',
                  builder: (context, state) => const MyPostsScreen(),
                ),
              ],
            ),
          ],
        ),
      ],
    ),

    // Notifications
    GoRoute(
      path: '/notifications',
      builder: (context, state) => const NotificationsScreen(),
    ),

    // Settings
    GoRoute(
      path: '/settings',
      builder: (context, state) => const SettingsScreen(),
    ),

    // Create Post
    GoRoute(
      path: '/create-post',
      builder: (context, state) {
        final postType = state.extra as PostType? ?? PostType.lost;

        return CreatePostScreen(initialType: postType);
      },
    ),
  ],
);

// Main Navigation Screen
class MainNavigationScreen extends ConsumerWidget {
  final StatefulNavigationShell navigationShell;

  const MainNavigationScreen({super.key, required this.navigationShell});

  void _onDestinationSelected(int index) {
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final unreadMessages = ref.watch(
      conversationsProvider.select(countUnreadMessages),
    );

    Widget chatIcon(IconData icon) => Badge.count(
      count: unreadMessages,
      isLabelVisible: unreadMessages > 0,
      child: Icon(icon),
    );

    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: _onDestinationSelected,
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.home_outlined),
            selectedIcon: const Icon(Icons.home_rounded),
            label: l10n.home,
          ),
          NavigationDestination(
            icon: const Icon(Icons.search_outlined),
            selectedIcon: const Icon(Icons.search_rounded),
            label: l10n.browse,
          ),
          NavigationDestination(
            icon: chatIcon(Icons.chat_bubble_outline_rounded),
            selectedIcon: chatIcon(Icons.chat_bubble_rounded),
            label: l10n.chats,
          ),
          NavigationDestination(
            icon: const Icon(Icons.person_outline_rounded),
            selectedIcon: const Icon(Icons.person_rounded),
            label: l10n.profile,
          ),
        ],
      ),
    );
  }
}

// Placeholder Screens
class PlaceholderScreen extends ConsumerWidget {
  final String titleKey;

  const PlaceholderScreen({super.key, required this.titleKey});

  String _getTitle(AppLocalizations l10n) {
    switch (titleKey) {
      case 'login':
        return l10n.login;
      case 'home':
        return l10n.home;
      case 'profile':
        return l10n.profile;
      default:
        return titleKey;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final userName = ref.watch(userNameProvider);

    final unreadCount = titleKey == 'home'
        ? ref.watch(notificationsProvider.select(countUnreadNotifications))
        : 0;

    return Scaffold(
      appBar: AppBar(
        title: Text(_getTitle(l10n)),
        actions: [
          IconButton(
            tooltip: l10n.settingsTooltip,
            onPressed: () {
              context.push('/settings');
            },
            icon: const Icon(Icons.settings_outlined, size: 26),
          ),
          if (titleKey == 'home')
            IconButton(
              tooltip: l10n.notificationsTooltip,
              onPressed: () {
                context.push('/notifications');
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
            Text(_getTitle(l10n)),
            const SizedBox(height: 20),
            Text(l10n.welcomeTo(userName)),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                context.go('/home');
              },
              child: Text(l10n.goToHome),
            ),
            ElevatedButton(
              onPressed: () {
                context.push('/notifications');
              },
              child: Text(l10n.notifications),
            ),
            ElevatedButton(
              onPressed: () {
                context.go('/chat');
              },
              child: Text(l10n.openChat),
            ),
          ],
        ),
      ),
    );
  }
}
