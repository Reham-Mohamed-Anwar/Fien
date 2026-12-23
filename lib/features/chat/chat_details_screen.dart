
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/app_localizations.dart';
import '../matches/match_banner.dart';
import 'chat_provider.dart';
import 'models/message_model.dart';
import 'widgets/message_receipt.dart';

class ChatDetailsScreen extends ConsumerStatefulWidget {
  final int conversationId;
  final int otherUserId;

  const ChatDetailsScreen({
    super.key,
    required this.conversationId,
    required this.otherUserId,
  });

  @override
  ConsumerState<ChatDetailsScreen> createState() =>
      _ChatDetailsScreenState();
}

class _ChatDetailsScreenState extends ConsumerState<ChatDetailsScreen> {
  final TextEditingController _messageController = TextEditingController();
  final TextEditingController _editController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  bool _sending = false;
  Timer? _messagesRefreshTimer;
  int? _lastSeenMessageId;

  AppLocalizations get l10n => AppLocalizations.of(context)!;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await _updateLastSeen();
    });

    _messagesRefreshTimer = Timer.periodic(
      const Duration(seconds: 5),
      (_) {
        if (!mounted) return;

        ref.invalidate(
          conversationMessagesProvider(widget.conversationId),
        );
      },
    );
  }

  @override
  void dispose() {
    _messagesRefreshTimer?.cancel();
    _messageController.dispose();
    _editController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _updateLastSeen() async {
    final userId = ref.read(currentChatUserIdProvider);
    if (userId == null) return;

    // The user may leave the chat before the request finishes, and the unread
    // badge must still be refreshed then.
    final container = ProviderScope.containerOf(context, listen: false);

    try {
      await container
          .read(chatRepositoryProvider)
          .updateLastSeen(widget.conversationId);

      container.invalidate(
        conversationMessagesProvider(widget.conversationId),
      );
      container.invalidate(conversationsProvider);
    } catch (e) {
      debugPrint('Update last seen failed: $e');
    }
  }

  // Messages that arrive while the chat is open are read immediately.
  void _markIncomingAsSeen(List<MessageModel> messages) {
    // Not while the app is in the background: the sender would see "seen" for
    // a message nobody looked at. The next refresh after returning marks it.
    if (const [
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
      AppLifecycleState.detached,
    ].contains(WidgetsBinding.instance.lifecycleState)) {
      return;
    }

    final currentUserId = ref.read(currentChatUserIdProvider);
    final incoming = messages.where((m) => m.senderId != currentUserId);

    if (incoming.isEmpty || incoming.last.id == _lastSeenMessageId) return;

    _lastSeenMessageId = incoming.last.id;
    _updateLastSeen();
  }

  Future<void> _sendMessage() async {
    final content = _messageController.text.trim();
    final userId = ref.read(currentChatUserIdProvider);

    if (content.isEmpty || userId == null || _sending) return;

    setState(() => _sending = true);

    try {
      await ref
          .read(chatRepositoryProvider)
          .sendMessage(
            conversationId: widget.conversationId,
              content: content,
          );

      _messageController.clear();

      ref.invalidate(
        conversationMessagesProvider(widget.conversationId),
      );
      ref.invalidate(conversationsProvider);

      await _updateLastSeen();

      if (_scrollController.hasClients) {
        await _scrollController.animateTo(
          _scrollController.position.maxScrollExtent + 100,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.couldNotSendMessage(e.toString())),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _sending = false);
      }
    }
  }

  Future<void> _editMessage(MessageModel message) async {
    _editController.text = message.content;

    final newContent = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(l10n.editMessage),
          content: TextField(
            controller: _editController,
            autofocus: true,
            minLines: 1,
            maxLines: 5,
            textAlign: TextAlign.start,
            decoration: InputDecoration(
              hintText: l10n.editMessageHint,
              border: const OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(l10n.cancelAction),
            ),
            ElevatedButton(
              onPressed: () {
                final value = _editController.text.trim();

                if (value.isNotEmpty) {
                  Navigator.pop(dialogContext, value);
                }
              },
              child: Text(l10n.saveAction),
            ),
          ],
        );
      },
    );

    if (newContent == null || newContent == message.content) return;

    final userId = ref.read(currentChatUserIdProvider);
    if (userId == null) return;

    try {
      await ref
          .read(chatRepositoryProvider)
          .editMessage(
            messageId: message.id,
              content: newContent,
          );

      ref.invalidate(
        conversationMessagesProvider(widget.conversationId),
      );
      ref.invalidate(conversationsProvider);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.messageUpdatedSuccess),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.couldNotEditMessage(e.toString())),
        ),
      );
    }
  }

  Future<void> _deleteMessage(MessageModel message) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(l10n.deleteMessageTitle),
          content: Text(l10n.confirmDeleteMessage),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: Text(l10n.cancelAction),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: Text(
                l10n.deleteAction,
                style: const TextStyle(color: Colors.red),
              ),
            ),
          ],
        );
      },
    );

    if (confirmed != true) return;

    final userId = ref.read(currentChatUserIdProvider);
    if (userId == null) return;

    try {
      await ref
          .read(chatRepositoryProvider)
          .deleteMessage(message.id);

      ref.invalidate(
        conversationMessagesProvider(widget.conversationId),
      );
      ref.invalidate(conversationsProvider);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.messageDeletedSuccess),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.couldNotDeleteMessage(e.toString())),
        ),
      );
    }
  }

  void _showMessageOptions(MessageModel message) {
    if (message.isDeleted) return;

    showModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) {
        return SafeArea(
          child: Wrap(
            children: [
              ListTile(
                leading: const Icon(Icons.edit_outlined),
                title: Text(l10n.editMessage),
                onTap: () {
                  Navigator.pop(sheetContext);
                  _editMessage(message);
                },
              ),
              ListTile(
                leading: const Icon(
                  Icons.delete_outline,
                  color: Colors.red,
                ),
                title: Text(
                  l10n.deleteMessage,
                  style: const TextStyle(color: Colors.red),
                ),
                onTap: () {
                  Navigator.pop(sheetContext);
                  _deleteMessage(message);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  String _formatTime(DateTime? date) {
    if (date == null) return '';

    final localDate = date.toLocal();

    return '${localDate.hour.toString().padLeft(2, '0')}:'
        '${localDate.minute.toString().padLeft(2, '0')}';
  }

  Widget _buildMessageBubble(
    MessageModel message,
    int currentUserId,
  ) {
    final isMine = message.senderId == currentUserId;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final receivedMessageColor = isDark
        ? const Color(0xFF1D3047)
        : Colors.grey.shade200;

    final receivedMessageTextColor = isDark
        ? const Color(0xFFF1F5F9)
        : Colors.black87;

    final sentMessageColor = isDark
        ? const Color(0xFF123B5D)
        : Colors.blue.shade600;

    final secondaryTextColor = isMine
        ? Colors.white70
        : isDark
            ? const Color(0xFF94A3B8)
            : Colors.grey.shade600;

    return Align(
      alignment: isMine
          ? AlignmentDirectional.centerEnd
          : AlignmentDirectional.centerStart,
      child: GestureDetector(
        onLongPress: isMine && !message.isDeleted
            ? () => _showMessageOptions(message)
            : null,
        child: Container(
          constraints: BoxConstraints(
            maxWidth: MediaQuery.of(context).size.width * 0.75,
          ),
          margin: const EdgeInsetsDirectional.fromSTEB(
            12,
            5,
            12,
            5,
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 10,
          ),
          decoration: BoxDecoration(
            color: isMine
                ? sentMessageColor
                : receivedMessageColor,
            borderRadius: BorderRadiusDirectional.only(
              topStart: const Radius.circular(16),
              topEnd: const Radius.circular(16),
              bottomStart: Radius.circular(isMine ? 16 : 4),
              bottomEnd: Radius.circular(isMine ? 4 : 16),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                message.isDeleted
                    ? l10n.deletedMessageLabel
                    : message.content,
                textAlign: TextAlign.start,
                style: TextStyle(
                  color: isMine
                      ? Colors.white
                      : receivedMessageTextColor,
                  fontSize: 15,
                  fontStyle: message.isDeleted
                      ? FontStyle.italic
                      : FontStyle.normal,
                ),
              ),
              const SizedBox(height: 5),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (message.isEdited && !message.isDeleted) ...[
                    Text(
                      l10n.messageEditedLabel,
                      style: TextStyle(
                        color: secondaryTextColor,
                        fontSize: 10,
                      ),
                    ),
                    const SizedBox(width: 5),
                  ],
                  Directionality(
                    textDirection: TextDirection.ltr,
                    child: Text(
                      _formatTime(message.sentAt),
                      style: TextStyle(
                        color: secondaryTextColor,
                        fontSize: 10,
                      ),
                    ),
                  ),
                  if (isMine && !message.isDeleted) ...[
                    const SizedBox(width: 6),
                    MessageReceipt(message: message),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final messagesAsync = ref.watch(
      conversationMessagesProvider(widget.conversationId),
    );

    ref.listen(conversationMessagesProvider(widget.conversationId), (_, next) {
      if (next.hasValue && !next.isLoading) {
        _markIncomingAsSeen(next.requireValue);
      }
    });

    final currentUserId = ref.watch(currentChatUserIdProvider);
final conversationsAsync = ref.watch(conversationsProvider);

final otherUserName = conversationsAsync.maybeWhen(
  data: (conversations) {
    for (final conversation in conversations) {
      if (conversation.conversationId == widget.conversationId) {
        return conversation.otherUserName;
      }
    }
    return null;
  },
  orElse: () => null,
);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final inputBackgroundColor = isDark
        ? const Color(0xFF1D3047)
        : Colors.grey.shade100;

    final inputTextColor = isDark
        ? const Color(0xFFF1F5F9)
        : Colors.black87;

    final inputHintColor = isDark
        ? const Color(0xFF94A3B8)
        : Colors.grey.shade600;

    final dividerColor = isDark
        ? const Color(0xFF30445C)
        : Colors.grey.shade300;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              otherUserName ?? l10n.userLabel(widget.otherUserId),
              style: const TextStyle(fontSize: 17),
            ),
            Text(
              l10n.chatTitle,
              style: const TextStyle(fontSize: 12),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          MatchBanner(otherUserId: widget.otherUserId),
          Expanded(
            child: messagesAsync.when(
              loading: () => const Center(
                child: CircularProgressIndicator(),
              ),
              error: (error, stackTrace) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.error_outline,
                        color: Colors.red,
                        size: 40,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        l10n.couldNotLoadMessages,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        error.toString(),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 10),
                      ElevatedButton(
                        onPressed: () {
                          ref.invalidate(
                            conversationMessagesProvider(
                              widget.conversationId,
                            ),
                          );
                        },
                        child: Text(l10n.tryAgain),
                      ),
                    ],
                  ),
                ),
              ),
              data: (messages) {
                if (messages.isEmpty) {
                  return Center(
                    child: Text(
                      l10n.noMessagesGreeting,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.grey),
                    ),
                  );
                }

                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (_scrollController.hasClients) {
                    _scrollController.jumpTo(
                      _scrollController.position.maxScrollExtent,
                    );
                  }
                });

                return RefreshIndicator(
                  onRefresh: () async {
                    ref.invalidate(
                      conversationMessagesProvider(
                        widget.conversationId,
                      ),
                    );

                    await ref.read(
                      conversationMessagesProvider(
                        widget.conversationId,
                      ).future,
                    );
                  },
                  child: ListView.builder(
                    controller: _scrollController,
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    itemCount: messages.length,
                    itemBuilder: (context, index) {
                      if (currentUserId == null) {
                        return const SizedBox.shrink();
                      }

                      return _buildMessageBubble(
                        messages[index],
                        currentUserId,
                      );
                    },
                  ),
                );
              },
            ),
          ),
          SafeArea(
            child: Container(
              padding: const EdgeInsetsDirectional.fromSTEB(
                12,
                8,
                12,
                8,
              ),
              decoration: BoxDecoration(
                color: Theme.of(context).scaffoldBackgroundColor,
                border: Border(
                  top: BorderSide(color: dividerColor),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _messageController,
                      minLines: 1,
                      maxLines: 5,
                      textAlign: TextAlign.start,
                      style: TextStyle(
                        color: inputTextColor,
                      ),
                      textCapitalization: TextCapitalization.sentences,
                      decoration: InputDecoration(
                        hintText: l10n.typeMessageHint,
                        hintStyle: TextStyle(
                          color: inputHintColor,
                        ),
                        filled: true,
                        fillColor: inputBackgroundColor,
                        contentPadding:
                            const EdgeInsetsDirectional.fromSTEB(
                          16,
                          10,
                          16,
                          10,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: BorderSide.none,
                        ),
                      ),
                      onSubmitted: (_) => _sendMessage(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    onPressed: _sending ? null : _sendMessage,
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.blue,
                      foregroundColor: Colors.white,
                    ),
                    icon: _sending
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.send),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
