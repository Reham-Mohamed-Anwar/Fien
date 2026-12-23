import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/app_localizations.dart';
import '../../chat/chat_provider.dart';
import '../providers/edit_post_provider.dart';
import '../posts_provider.dart';
import '../widgets/screen_message.dart';
import 'create_post_screen.dart';

/// Loads the post, then hands it to the same form that creates posts. The
/// server checks the owner again when the changes are saved.
class EditPostScreen extends ConsumerWidget {
  final int postId;

  const EditPostScreen({super.key, required this.postId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final editableAsync = ref.watch(editablePostProvider(postId));
    final editable = editableAsync.value;
    final currentUserId = ref.watch(currentChatUserIdProvider);

    if (editable != null &&
        editable.post.ownerId == currentUserId &&
        !editable.post.isCompleted) {
      return CreatePostScreen(editing: editable);
    }

    return Scaffold(
      appBar: AppBar(title: Text(l10n.editPost)),
      body: editableAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => ScreenMessage(
          icon: Icons.cloud_off_rounded,
          text: l10n.couldNotLoadPost,
          action: FilledButton(
            onPressed: () {
              ref.invalidate(postDetailsProvider(postId));
              ref.invalidate(editablePostProvider(postId));
            },
            child: Text(l10n.tryAgain),
          ),
        ),
        data: (editable) => ScreenMessage(
          icon: Icons.lock_outline_rounded,
          text: editable == null
              ? l10n.postUnavailable
              : editable.post.isCompleted
              ? l10n.completedPostNotEditable
              : l10n.notYourPost,
        ),
      ),
    );
  }
}
