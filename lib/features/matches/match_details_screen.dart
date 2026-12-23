import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/network/api_client.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/app_localizations.dart';
import '../chat/chat_provider.dart';
import '../notifications/notifications_provider.dart';
import '../posts/category_labels.dart';
import '../posts/models/post_model.dart';
import '../posts/posts_provider.dart';
import '../posts/widgets/info_banner.dart';
import '../posts/widgets/screen_message.dart';
import 'match_model.dart';
import 'match_provider.dart';

/// Every step from a possible match to the returned item. The server decides
/// which actions are available; this screen only shows them.
class MatchDetailsScreen extends ConsumerStatefulWidget {
  final int matchId;

  /// Opened from the chat with the other user, so "back" returns to it.
  final bool fromChat;

  const MatchDetailsScreen({
    super.key,
    required this.matchId,
    this.fromChat = false,
  });

  @override
  ConsumerState<MatchDetailsScreen> createState() => _MatchDetailsScreenState();
}

class _MatchDetailsScreenState extends ConsumerState<MatchDetailsScreen> {
  bool _busy = false;

  AppLocalizations get l10n => AppLocalizations.of(context)!;

  void _showMessage(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  /// Asks first, runs [action], then reloads everything it may have changed.
  Future<void> _run(
    MatchModel match, {
    required String title,
    required String question,
    bool destructive = false,
    required Future<void> Function() action,
  }) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: Text(question),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(l10n.cancelAction),
          ),
          FilledButton(
            key: const ValueKey('confirm-action'),
            style: destructive
                ? FilledButton.styleFrom(
                    backgroundColor: AppTheme.error,
                    foregroundColor: Colors.white,
                  )
                : null,
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(title),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted || _busy) return;

    setState(() => _busy = true);

    // The lists must be refreshed even if the user leaves meanwhile.
    final container = ProviderScope.containerOf(context, listen: false);
    String message;

    try {
      await action();
      message = l10n.matchUpdated;
    } on ApiException catch (e) {
      message = switch (e.statusCode) {
        403 => l10n.actionNotAllowed,
        404 || 409 => l10n.actionOutdated,
        _ => l10n.actionFailed,
      };
    } catch (_) {
      message = l10n.actionFailed;
    }

    // Also after a failure: the other user may have changed the status.
    container
      ..invalidate(matchDetailsProvider(match.id))
      ..invalidate(matchesWithUserProvider(match.otherUserId))
      ..invalidate(postsProvider)
      ..invalidate(myPostsProvider)
      ..invalidate(postDetailsProvider(match.lostPost.id))
      ..invalidate(postDetailsProvider(match.foundPost.id))
      ..invalidate(notificationsProvider);

    if (!mounted) return;

    try {
      // Keep the buttons locked until the new status is on the screen.
      await container.read(matchDetailsProvider(match.id).future);
    } catch (_) {
      // The screen shows the loading error itself.
    }

    if (!mounted) return;

    setState(() => _busy = false);
    _showMessage(message);
  }

  Future<void> _respond(MatchModel match, {required bool confirm}) => _run(
    match,
    title: confirm ? l10n.confirmMatch : l10n.rejectMatch,
    question: confirm ? l10n.confirmMatchQuestion : l10n.rejectMatchQuestion,
    destructive: !confirm,
    action: () => ref
        .read(notificationRepositoryProvider)
        .respondToMatch(
          matchId: match.id,
          response: confirm ? 'CONFIRMED' : 'REJECTED',
        ),
  );

  Future<void> _openConversation(MatchModel match) async {
    if (widget.fromChat) {
      context.pop();
      return;
    }

    setState(() => _busy = true);

    try {
      final conversationId = await ref
          .read(chatRepositoryProvider)
          .createConversation(match.otherUserId);

      ref.invalidate(conversationsProvider);

      if (mounted) {
        context.push('/chat/$conversationId/${match.otherUserId}');
      }
    } catch (_) {
      if (mounted) _showMessage(l10n.actionFailed);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final matchAsync = ref.watch(matchDetailsProvider(widget.matchId));
    final match = matchAsync.value;

    return Scaffold(
      appBar: AppBar(
        title: Text(match == null ? l10n.matchDetails : _title(match)),
      ),
      body: matchAsync.when(
        // Keep showing the last known status while a refresh is running.
        skipLoadingOnReload: true,
        skipError: true,
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => ScreenMessage(
          icon: Icons.cloud_off_rounded,
          text: l10n.couldNotLoadMatch,
          action: FilledButton(
            onPressed: () =>
                ref.invalidate(matchDetailsProvider(widget.matchId)),
            child: Text(l10n.tryAgain),
          ),
        ),
        data: (match) => match == null
            ? ScreenMessage(
                icon: Icons.search_off_rounded,
                text: l10n.postUnavailable,
              )
            : ListView(
                padding: const EdgeInsets.all(16),
                children: _content(match),
              ),
      ),
      bottomNavigationBar: match == null
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 8,
                  children: [
                    if (_busy) const LinearProgressIndicator(),
                    ..._buttons(match),
                  ],
                ),
              ),
            ),
    );
  }

  String _title(MatchModel match) {
    if (match.isCompleted) return l10n.itemReturned;
    if (match.isClosed || !match.isConfirmed) return l10n.matchDetails;
    if (match.isHandoverPending) {
      return match.isFinder
          ? l10n.waitingForConfirmation
          : l10n.handoverRequest;
    }
    return match.can(MatchAction.requestHandover)
        ? l10n.confirmHandover
        : l10n.matchDetails;
  }

  List<Widget> _content(MatchModel match) {
    final name = match.otherUserName;

    final details = switch (match) {
      MatchModel(isCompleted: true) => [
        InfoBanner(
          color: AppTheme.success,
          icon: Icons.check_circle_outline_rounded,
          title: l10n.itemReturned,
          message: l10n.itemReturnedHint,
        ),
      ],
      MatchModel(isClosed: true) => [
        InfoBanner(
          color: AppTheme.information,
          icon: Icons.info_outline_rounded,
          title: l10n.matchClosed,
          message: l10n.matchClosedHint,
        ),
      ],
      MatchModel(isConfirmed: false) => [
        _StepTile(
          name: l10n.you,
          done: match.myResponse == 'CONFIRMED',
          pendingLabel: l10n.awaitingYourDecision,
        ),
        _StepTile(
          name: name,
          done: match.otherResponse == 'CONFIRMED',
          pendingLabel: l10n.awaitingConfirmation,
        ),
        InfoBanner(
          color: AppTheme.information,
          icon: Icons.info_outline_rounded,
          title: l10n.checkBeforeHandover,
          message: l10n.checkBeforeHandoverHint,
        ),
      ],
      MatchModel(isHandoverPending: true) => [
        Text(
          l10n.pendingPostsActive,
          style: const TextStyle(
            color: AppTheme.warning,
            fontWeight: FontWeight.w600,
          ),
        ),
        _StepTile(
          name: match.isFinder ? l10n.you : name,
          done: true,
          pendingLabel: '',
        ),
        _StepTile(
          name: match.isFinder ? name : l10n.you,
          done: false,
          pendingLabel: match.isFinder
              ? l10n.awaitingConfirmation
              : l10n.awaitingYourDecision,
        ),
        if (match.isFinder)
          Text(l10n.waitForOther(name))
        else
          InfoBanner(
            color: AppTheme.information,
            icon: Icons.info_outline_rounded,
            title: l10n.didYouReceive,
            message: l10n.didYouReceiveHint,
          ),
      ],
      _ => [
        if (match.isHandoverRejected)
          InfoBanner(
            color: AppTheme.error,
            icon: Icons.info_outline_rounded,
            title: l10n.requestRejected,
            message: l10n.requestRejectedHint,
          ),
        if (match.can(MatchAction.requestHandover)) ...[
          InfoBanner(
            color: AppTheme.warning,
            icon: Icons.warning_amber_rounded,
            title: l10n.confirmAfterReturn,
            message: l10n.confirmAfterReturnHint,
          ),
          _StepTile(
            name: '1 · ${l10n.you}',
            done: false,
            pendingLabel: l10n.sendHandoverRequest,
          ),
          _StepTile(
            name: '2 · ${l10n.otherConfirms(name)}',
            done: false,
            pendingLabel: l10n.awaitingConfirmation,
          ),
        ] else
          InfoBanner(
            color: AppTheme.information,
            icon: Icons.info_outline_rounded,
            title: l10n.statusMatched,
            message: match.isFinder
                ? l10n.handoverBusy
                : l10n.receiverWaits(name),
          ),
      ],
    };

    return [
      Text(
        l10n.handoverWith(name),
        style: Theme.of(context).textTheme.titleMedium,
      ),
      _PostTile(post: match.lostPost),
      _PostTile(post: match.foundPost),
      ...details,
    ].expand((widget) => [widget, const SizedBox(height: 12)]).toList();
  }

  List<Widget> _buttons(MatchModel match) {
    VoidCallback? unlessBusy(VoidCallback action) => _busy ? null : action;

    return [
      if (match.can(MatchAction.respondToMatch)) ...[
        FilledButton(
          onPressed: unlessBusy(() => _respond(match, confirm: true)),
          child: Text(l10n.confirmMatch),
        ),
        OutlinedButton(
          onPressed: unlessBusy(() => _respond(match, confirm: false)),
          child: Text(l10n.rejectMatch),
        ),
      ],
      if (match.can(MatchAction.requestHandover))
        FilledButton(
          onPressed: unlessBusy(
            () => _run(
              match,
              title: l10n.sendHandoverRequest,
              question: l10n.sendHandoverQuestion,
              action: () =>
                  ref.read(matchRepositoryProvider).requestHandover(match.id),
            ),
          ),
          child: Text(l10n.sendHandoverRequest),
        ),
      if (match.can(MatchAction.confirmReceipt))
        FilledButton(
          onPressed: unlessBusy(
            () => _run(
              match,
              title: l10n.confirmReceipt,
              question: l10n.confirmReceiptQuestion,
              action: () =>
                  ref.read(matchRepositoryProvider).confirmReceipt(match.id),
            ),
          ),
          child: Text(l10n.confirmReceipt),
        ),
      if (match.can(MatchAction.rejectHandover))
        OutlinedButton(
          onPressed: unlessBusy(
            () => _run(
              match,
              title: l10n.rejectRequest,
              question: l10n.rejectRequestQuestion,
              destructive: true,
              action: () =>
                  ref.read(matchRepositoryProvider).rejectHandover(match.id),
            ),
          ),
          child: Text(l10n.rejectRequest),
        ),
      if (match.isCompleted)
        FilledButton(
          onPressed: unlessBusy(() => context.go('/profile/my-posts')),
          child: Text(l10n.seeMyPosts),
        ),
      TextButton.icon(
        onPressed: unlessBusy(() => _openConversation(match)),
        icon: const Icon(Icons.chat_bubble_outline_rounded),
        label: Text(
          widget.fromChat ? l10n.backToConversation : l10n.openConversation,
        ),
      ),
    ];
  }
}

class _PostTile extends StatelessWidget {
  final PostModel post;

  const _PostTile({required this.post});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isLost = post.type == PostType.lost;

    return Card(
      margin: EdgeInsets.zero,
      child: ListTile(
        leading: Icon(
          categoryIcon(post.category),
          color: isLost ? AppTheme.warning : AppTheme.information,
        ),
        title: Text(post.title),
        subtitle: Text(
          [
            isLost ? l10n.lost : l10n.found,
            categoryLabel(l10n, post.category),
            post.city,
            '${post.date.day}/${post.date.month}/${post.date.year}',
          ].join(' · '),
        ),
        trailing: const Icon(Icons.chevron_right_rounded),
        onTap: () => context.push('/posts/${post.id}'),
      ),
    );
  }
}

/// One person's part of a confirmation.
class _StepTile extends StatelessWidget {
  final String name;
  final bool done;
  final String pendingLabel;

  const _StepTile({
    required this.name,
    required this.done,
    required this.pendingLabel,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Card(
      margin: EdgeInsets.zero,
      color: done ? AppTheme.success.withValues(alpha: 0.18) : null,
      child: ListTile(
        leading: Icon(
          done ? Icons.check_rounded : Icons.person_outline_rounded,
          color: done ? AppTheme.success : null,
        ),
        title: Text(name),
        subtitle: Text(done ? l10n.confirmedLabel : pendingLabel),
      ),
    );
  }
}
