import 'package:flutter/material.dart';

import '../../../l10n/app_localizations.dart';
import '../models/message_model.dart';

/// One dot: sent. Two dots: delivered. Two colored dots: seen.
class MessageReceipt extends StatelessWidget {
  final MessageModel message;

  const MessageReceipt({super.key, required this.message});

  // Clearly different from white on the blue bubble in both themes.
  static const _seenColor = Color(0xFFFFC94D);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final seen = message.seenAt != null;
    final delivered = seen || message.deliveredAt != null;

    return Semantics(
      label: seen
          ? l10n.messageSeen
          : delivered
          ? l10n.messageDelivered
          : l10n.messageSent,
      container: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < (delivered ? 2 : 1); i++)
            Container(
              key: ValueKey('dot-$i'),
              width: 6,
              height: 6,
              margin: EdgeInsetsDirectional.only(start: i == 0 ? 0 : 3),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: seen ? _seenColor : Colors.white70,
              ),
            ),
        ],
      ),
    );
  }
}
