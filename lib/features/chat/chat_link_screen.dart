import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/app_localizations.dart';
import '../posts/widgets/screen_message.dart';
import 'chat_details_screen.dart';
import 'chat_provider.dart';

/// Opens a chat when only its ID is known, for example from a notification.
/// The server decides whether the signed-in user may see it.
class ChatLinkScreen extends ConsumerWidget {
  final int conversationId;

  const ChatLinkScreen({super.key, required this.conversationId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final conversationAsync = ref.watch(conversationProvider(conversationId));
    final conversation = conversationAsync.value;

    if (conversation != null) {
      return ChatDetailsScreen(
        conversationId: conversation.conversationId,
        otherUserId: conversation.otherUserId,
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(l10n.chatTitle)),
      body: conversationAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => ScreenMessage(
          icon: Icons.cloud_off_rounded,
          text: l10n.couldNotLoadMessages,
          action: FilledButton(
            onPressed: () =>
                ref.invalidate(conversationProvider(conversationId)),
            child: Text(l10n.tryAgain),
          ),
        ),
        data: (_) => ScreenMessage(
          icon: Icons.speaker_notes_off_outlined,
          text: l10n.conversationUnavailable,
        ),
      ),
    );
  }
}
