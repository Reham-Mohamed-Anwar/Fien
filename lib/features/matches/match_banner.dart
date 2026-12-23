import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_theme.dart';
import '../../l10n/app_localizations.dart';
import 'match_model.dart';
import 'match_provider.dart';

/// Shown above a chat: the matched item the two users are talking about and
/// the next step of its return.
class MatchBanner extends ConsumerWidget {
  final int otherUserId;

  const MatchBanner({super.key, required this.otherUserId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final matches = [...?ref.watch(matchesWithUserProvider(otherUserId)).value];

    // A match waiting for this user comes first, a finished one last.
    int rank(MatchModel match) => match.availableActions.isNotEmpty
        ? 0
        : match.isCompleted
        ? 2
        : 1;
    matches.sort((a, b) => rank(a).compareTo(rank(b)));

    if (matches.isEmpty) return const SizedBox.shrink();

    return Column(
      children: [
        for (final match in matches.take(2))
          if (!match.isCompleted || match == matches.first)
            _MatchTile(match: match),
      ],
    );
  }
}

class _MatchTile extends StatelessWidget {
  final MatchModel match;

  const _MatchTile({required this.match});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    final (text, color) = switch (match) {
      MatchModel(isCompleted: true) => (l10n.itemReturned, AppTheme.success),
      MatchModel(isConfirmed: false) => (
        l10n.possibleMatch,
        AppTheme.information,
      ),
      MatchModel(isHandoverPending: true, isFinder: true) => (
        l10n.waitingForConfirmation,
        AppTheme.warning,
      ),
      MatchModel(isHandoverPending: true) => (
        l10n.didYouReceive,
        AppTheme.warning,
      ),
      MatchModel(isFinder: true) => (
        l10n.requestHandoverConfirmation,
        AppTheme.discoveryAccent,
      ),
      _ => (l10n.statusMatched, AppTheme.information),
    };

    return Material(
      color: color.withValues(alpha: 0.12),
      child: ListTile(
        dense: true,
        leading: Icon(Icons.handshake_outlined, color: color),
        title: Text(
          match.myPost.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Text(text),
        trailing: const Icon(Icons.chevron_right_rounded),
        onTap: () => context.push('/matches/${match.id}?fromChat=true'),
      ),
    );
  }
}
