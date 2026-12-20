
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_theme.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/providers/user_provider.dart';
import '../notifications/notifications_provider.dart';
import '../posts/models/post_model.dart';
import '../posts/posts_provider.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final userName = ref.watch(userNameProvider);
    final postsAsync = ref.watch(postsProvider);
    final posts = (postsAsync.asData?.value ?? <PostModel>[])
        .where((post) => !post.isCompleted)
        .toList()
      ..sort((a, b) => b.date.compareTo(a.date));

    final lostCount =
        posts.where((post) => post.type == PostType.lost).length;
    final foundCount =
        posts.where((post) => post.type == PostType.found).length;

    final unreadCount = ref.watch(unreadNotificationsCountProvider);

    final categories = [
      _CategoryItem(l10n.bags, Icons.backpack_outlined),
      _CategoryItem(l10n.electronics, Icons.devices_outlined),
      _CategoryItem(l10n.accessories, Icons.watch_outlined),
      _CategoryItem(l10n.clothing, Icons.checkroom_outlined),
      _CategoryItem(
        l10n.booksAndStationery,
        Icons.menu_book_outlined,
      ),
      _CategoryItem(l10n.keysAndOthers, Icons.key_outlined),
      _CategoryItem(
        l10n.identification,
        Icons.badge_outlined,
      ),
      _CategoryItem(
        l10n.officialDocuments,
        Icons.description_outlined,
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('F!en'),
        actions: [
          IconButton(
            tooltip: l10n.notificationsTooltip,
            onPressed: () => context.push('/notifications'),
            icon: _NotificationIcon(unreadCount: unreadCount),
          ),
          const SizedBox(width: 8),
        ],
      ),

      floatingActionButton: FloatingActionButton(
        tooltip: l10n.createPost,
        onPressed: () => _showCreateOptions(context, l10n),
        backgroundColor: AppTheme.discoveryAccent,
        foregroundColor: const Color(0xFF071923),
        child: const Icon(Icons.add, size: 28),
      ),

      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  // Welcome
                  Text(
                    l10n.welcomeBack,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),

                  Text(
                    userName,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: AppTheme.egyptianTeal,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),

                  Text(
                    l10n.homeIntro,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurface
                          .withValues(alpha: 0.7),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Search
                  InkWell(
                    onTap: () => context.go('/posts'),
                    borderRadius: BorderRadius.circular(14),
                    child: IgnorePointer(
                      child: TextField(
                        decoration: InputDecoration(
                          hintText: l10n.searchHomeHint,
                          prefixIcon: const Icon(Icons.search),
                          suffixIcon: const Icon(Icons.tune),
                          filled: true,
                          fillColor: isDark
                              ? AppTheme.darkSurface
                              : AppTheme.lightSurface,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Lost and Found counters
                  Row(
                    children: [
                      Expanded(
                        child: _CountCard(
                          title: l10n.lostItems,
                          count: lostCount,
                          icon: Icons.search_off_rounded,
                          color: AppTheme.warning,
                          onTap: () => context.go('/posts'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _CountCard(
                          title: l10n.foundItems,
                          count: foundCount,
                          icon: Icons.check_circle_outline_rounded,
                          color: AppTheme.information,
                          onTap: () => context.go('/posts'),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 28),

                  // Categories
                  _SectionHeader(title: l10n.categories),
                  const SizedBox(height: 14),

                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: categories.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 4,
                      crossAxisSpacing: 10,
                      mainAxisSpacing: 14,
                      childAspectRatio: 0.82,
                    ),
                    itemBuilder: (context, index) {
                      final category = categories[index];

                      return InkWell(
                        borderRadius: BorderRadius.circular(14),
                        onTap: () => context.go('/posts'),
                        child: Column(
                          children: [
                            Container(
                              width: 54,
                              height: 54,
                              decoration: BoxDecoration(
                                color: isDark
                                    ? AppTheme.darkElevated
                                    : AppTheme.lightElevated,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Icon(
                                category.icon,
                                color: AppTheme.egyptianTeal,
                                size: 26,
                              ),
                            ),
                            const SizedBox(height: 7),
                            Text(
                              category.title,
                              maxLines: 2,
                              textAlign: TextAlign.center,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodySmall?.copyWith(
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 20),

                  // Recent posts
                  _SectionHeader(
                    title: l10n.recentPosts,
                    actionLabel: l10n.seeAll,
                    onAction: () => context.go('/posts'),
                  ),
                  const SizedBox(height: 14),

                  if (postsAsync.isLoading && !postsAsync.hasValue)
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.all(24),
                        child: CircularProgressIndicator(),
                      ),
                    )
                  else if (postsAsync.hasError && !postsAsync.hasValue)
                    Column(
                      children: [
                        const _EmptyPostsMessage(
                          message: 'Could not load posts.',
                        ),
                        TextButton(
                          onPressed: () => ref.invalidate(postsProvider),
                          child: const Text('Retry'),
                        ),
                      ],
                    )
                  else if (posts.isEmpty)
                    _EmptyPostsMessage(
                      message: l10n.noPostsFound,
                    )
                  else
                    ...posts.take(3).map(
                          (post) => Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: _RecentPostCard(post: post),
                          ),
                        ),

                  const SizedBox(height: 80),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Show Lost / Found options
  void _showCreateOptions(
    BuildContext context,
    AppLocalizations l10n,
  ) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.createPost,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 16),

                // Create Lost Post
                ListTile(
                  leading: const Icon(
                    Icons.search_off_rounded,
                    color: AppTheme.warning,
                  ),
                  title: Text(l10n.createLostPost),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    context.push(
                      '/create-post',
                      extra: PostType.lost,
                    );
                  },
                ),

                // Create Found Post
                ListTile(
                  leading: const Icon(
                    Icons.check_circle_outline_rounded,
                    color: AppTheme.information,
                  ),
                  title: Text(l10n.createFoundPost),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    context.push(
                      '/create-post',
                      extra: PostType.found,
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// Notification Icon
class _NotificationIcon extends StatelessWidget {
  final int unreadCount;

  const _NotificationIcon({required this.unreadCount});

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        const Icon(Icons.notifications_outlined, size: 27),
        if (unreadCount > 0)
          Positioned(
            right: -7,
            top: -6,
            child: Container(
              padding: const EdgeInsets.all(4),
              constraints: const BoxConstraints(
                minWidth: 18,
                minHeight: 18,
              ),
              decoration: const BoxDecoration(
                color: AppTheme.error,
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
    );
  }
}

// Counter Card
class _CountCard extends StatelessWidget {
  final String title;
  final int count;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _CountCard({
    required this.title,
    required this.count,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: color, size: 25),
              const SizedBox(height: 12),
              Text(
                count.toString(),
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Section Header
class _SectionHeader extends StatelessWidget {
  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  const _SectionHeader({
    required this.title,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
        ),
        if (actionLabel != null)
          TextButton(
            onPressed: onAction,
            child: Text(actionLabel!),
          ),
      ],
    );
  }
}

// Recent Post Card
class _RecentPostCard extends StatelessWidget {
  final PostModel post;

  const _RecentPostCard({required this.post});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isLost = post.type == PostType.lost;
    final statusColor =
        isLost ? AppTheme.warning : AppTheme.information;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Container(
              width: 54,
              height: 54,
              decoration: BoxDecoration(
                color: statusColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                isLost
                    ? Icons.search_off_rounded
                    : Icons.check_circle_outline_rounded,
                color: statusColor,
                size: 27,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    post.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    '${post.city}, ${post.governorate}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall,
                  ),
                  const SizedBox(height: 5),
                  Row(
                    children: [
                      Icon(
                        Icons.category_outlined,
                        size: 13,
                        color: theme.colorScheme.onSurface
                            .withValues(alpha: 0.65),
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          post.category,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall,
                        ),
                      ),
                      Text(
                        _formatDate(post.date),
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    return '$day/$month/${date.year}';
  }
}

// Category Item
class _CategoryItem {
  final String title;
  final IconData icon;

  const _CategoryItem(this.title, this.icon);
}

// Empty Posts Message
class _EmptyPostsMessage extends StatelessWidget {
  final String message;

  const _EmptyPostsMessage({required this.message});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Center(
        child: Text(
          message,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
      ),
    );
  }
}



