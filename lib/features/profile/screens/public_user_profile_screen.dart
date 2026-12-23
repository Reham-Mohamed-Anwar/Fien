
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/providers/api_client_provider.dart';
import '../../chat/chat_provider.dart';
import '../../posts/models/post_model.dart';
import '../../../l10n/app_localizations.dart';
import '../../posts/category_labels.dart';
import '../models/public_user_profile_model.dart';
import '../providers/public_user_profile_provider.dart';

class PublicUserProfileScreen extends ConsumerWidget {
  final int userId;

  const PublicUserProfileScreen({
    super.key,
    required this.userId,
  });

  String _formatDate(DateTime? date) {
    if (date == null) return 'Unknown';

    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  }

  Future<void> _openChat(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final currentUserId = ref.read(currentChatUserIdProvider);

    if (currentUserId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please log in to send messages.'),
        ),
      );
      return;
    }

    if (currentUserId == userId) return;

    try {
      final conversationId = await ref
          .read(chatRepositoryProvider)
          .createConversation(userId);

      ref.invalidate(conversationsProvider);

      if (!context.mounted) return;

      context.push('/chat/$conversationId/$userId');
    } catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not open conversation: $e'),
        ),
      );
    }
  }

  Widget _buildProfileHeader(
    BuildContext context,
    WidgetRef ref,
    PublicUserProfile profile,
  ) {
    final theme = Theme.of(context);
    final currentUserId = ref.watch(currentChatUserIdProvider);
    final isOwnProfile = currentUserId == userId;

    final imageUrl = profile.profileImage;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            CircleAvatar(
              radius: 48,
              backgroundColor:
                  theme.colorScheme.primaryContainer,
              backgroundImage:
                  imageUrl != null && imageUrl.isNotEmpty
                      ? NetworkImage(imageUrl)
                      : null,
              child: imageUrl == null || imageUrl.isEmpty
                  ? const Icon(Icons.person, size: 48)
                  : null,
            ),
            const SizedBox(height: 14),

            Text(
              profile.userName,
              style: theme.textTheme.headlineSmall,
              textAlign: TextAlign.center,
            ),

            if (profile.governorate != null &&
                profile.governorate!.trim().isNotEmpty) ...[
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.location_on_outlined,
                    size: 18,
                  ),
                  const SizedBox(width: 5),
                  Text(profile.governorate!),
                ],
              ),
            ],

            const SizedBox(height: 8),

            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.calendar_month_outlined,
                  size: 17,
                ),
                const SizedBox(width: 5),
                Text(
                  'Member since ${_formatDate(profile.createdAt)}',
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),

            if (!isOwnProfile) ...[
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () => _openChat(context, ref),
                  icon: const Icon(Icons.chat_outlined),
                  label: const Text('Message'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildPostCard(
    BuildContext context,
    WidgetRef ref,
    PostModel post,
  ) {
    final theme = Theme.of(context);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (post.imageUrl != null &&
              post.imageUrl!.isNotEmpty)
            Image.network(
              Uri.parse(
                ref.read(apiClientProvider).baseUrl,
              ).resolve(post.imageUrl!).toString(),
              width: double.infinity,
              height: 190,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  height: 120,
                  color: theme.colorScheme.surfaceContainerHighest,
                  child: const Center(
                    child: Icon(Icons.image_not_supported_outlined),
                  ),
                );
              },
            ),

          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Chip(
                      label: Text(
                        post.type == PostType.lost
                            ? 'LOST'
                            : 'FOUND',
                      ),
                      backgroundColor:
                          post.type == PostType.lost
                              ? theme.colorScheme.errorContainer
                              : theme.colorScheme.secondaryContainer,
                    ),
                    const Spacer(),
                    if (post.isMatched)
                      const Chip(
                        label: Text('MATCHED'),
                      ),
                  ],
                ),

                const SizedBox(height: 8),

                Text(
                  post.title,
                  style: theme.textTheme.titleMedium,
                ),

                if (post.description.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(post.description),
                ],

                const SizedBox(height: 12),

                Row(
                  children: [
                    const Icon(Icons.category_outlined, size: 17),
                    const SizedBox(width: 5),
                    Expanded(child: Text(categoryLabel(
                            AppLocalizations.of(context)!,
                            post.category,
                          ))),
                  ],
                ),

                const SizedBox(height: 6),

                Row(
                  children: [
                    const Icon(Icons.location_on_outlined, size: 17),
                    const SizedBox(width: 5),
                    Expanded(
                      child: Text(
                        '${post.city}, ${post.governorate}',
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 6),

                Row(
                  children: [
                    const Icon(Icons.calendar_today_outlined, size: 16),
                    const SizedBox(width: 5),
                    Text(_formatDate(post.date)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPosts(
    BuildContext context,
    WidgetRef ref,
  ) {
    final postsAsync = ref.watch(publicUserPostsProvider(userId));

    return postsAsync.when(
      loading: () => const Padding(
        padding: EdgeInsets.all(30),
        child: Center(
          child: CircularProgressIndicator(),
        ),
      ),
      error: (error, stackTrace) => Column(
        children: [
          const Text('Could not load user posts.'),
          TextButton(
            onPressed: () {
              ref.invalidate(publicUserPostsProvider(userId));
            },
            child: const Text('Try Again'),
          ),
        ],
      ),
      data: (posts) {
        if (posts.isEmpty) {
          return const Padding(
            padding: EdgeInsets.all(30),
            child: Center(
              child: Column(
                children: [
                  Icon(Icons.inventory_2_outlined, size: 45),
                  SizedBox(height: 12),
                  Text('No posts yet.'),
                ],
              ),
            ),
          );
        }

        return Column(
          children: posts
              .map((post) => _buildPostCard(context, ref, post))
              .toList(),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileAsync = ref.watch(
      publicUserProfileProvider(userId),
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('User Profile'),
      ),
      body: profileAsync.when(
        loading: () => const Center(
          child: CircularProgressIndicator(),
        ),
        error: (error, stackTrace) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.error_outline,
                  color: Colors.red,
                  size: 45,
                ),
                const SizedBox(height: 12),
                const Text('Could not load user profile.'),
                const SizedBox(height: 8),
                Text(
                  error.toString(),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: () {
                    ref.invalidate(
                      publicUserProfileProvider(userId),
                    );
                  },
                  child: const Text('Try Again'),
                ),
              ],
            ),
          ),
        ),
        data: (profile) => RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(publicUserProfileProvider(userId));
            ref.invalidate(publicUserPostsProvider(userId));

            await Future.wait([
              ref.read(publicUserProfileProvider(userId).future),
              ref.read(publicUserPostsProvider(userId).future),
            ]);
          },
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            children: [
              _buildProfileHeader(context, ref, profile),

              const SizedBox(height: 24),

              Text(
                'Posts',
                style: Theme.of(context).textTheme.titleLarge,
              ),

              const SizedBox(height: 14),

              _buildPosts(context, ref),
            ],
          ),
        ),
      ),
    );
  }
}
