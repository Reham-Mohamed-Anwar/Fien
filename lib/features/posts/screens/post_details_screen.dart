import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../l10n/app_localizations.dart';
import '../category_labels.dart';
import '../posts_provider.dart';
import '../posts_screen.dart';
import '../widgets/screen_message.dart';

class PostDetailsScreen extends ConsumerWidget {
  final int postId;

  /// Set when the post is opened from a match notification.
  final int? matchId;

  const PostDetailsScreen({super.key, required this.postId, this.matchId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final postAsync = ref.watch(postDetailsProvider(postId));

    return Scaffold(
      appBar: AppBar(title: Text(l10n.postDetails)),
      body: postAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => ScreenMessage(
          icon: Icons.cloud_off_rounded,
          text: l10n.couldNotLoadPost,
          action: FilledButton(
            onPressed: () => ref.invalidate(postDetailsProvider(postId)),
            child: Text(l10n.tryAgain),
          ),
        ),
        data: (post) => post == null
            ? ScreenMessage(
                icon: Icons.search_off_rounded,
                text: l10n.postUnavailable,
              )
            : SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    PostCard(
                      post: post,
                      categoryLabel: categoryLabel(l10n, post.category),
                      l10n: l10n,
                      showFullDescription: true,
                      onDeleted: () => context.canPop()
                          ? context.pop()
                          : context.go('/home'),
                    ),
                    if (matchId != null) ...[
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        onPressed: () => context.push('/matches/$matchId'),
                        icon: const Icon(Icons.auto_awesome_outlined),
                        label: Text(l10n.reviewMatch),
                      ),
                    ],
                  ],
                ),
              ),
      ),
    );
  }
}
