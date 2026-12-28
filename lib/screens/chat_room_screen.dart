import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../services/auth_service.dart';
import '../services/chat_store.dart';
import '../theme.dart';
import '../widgets/common.dart';

String _two(int v) => v.toString().padLeft(2, '0');

String _timeLabel(DateTime d) =>
    '${_two(d.hour)}:${_two(d.minute)}';

String _dayLabel(DateTime d) =>
    '${_two(d.day)}.${_two(d.month)}.${d.year}';

class ChatRoomScreen extends StatefulWidget {
  const ChatRoomScreen({super.key, required this.peer});

  final ChatUser peer;

  @override
  State<ChatRoomScreen> createState() => _ChatRoomScreenState();
}

class _ChatRoomScreenState extends State<ChatRoomScreen> {
  final _controller = TextEditingController();
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    chatStore
        .syncFromFirestore(appState.userEmail, widget.peer.email)
        .then((_) => _scrollToEnd());
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToEnd() {
    if (!_scrollController.hasClients) return;
    _scrollController.animateTo(
      0,
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOut,
    );
  }

  Future<void> _send() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    _controller.clear();
    await chatStore.send(
      me: appState.userEmail,
      peer: widget.peer.email,
      text: text,
    );
    _scrollToEnd();
  }

  Future<void> _deleteChat() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: dialogContext.card,
        title: Text(
          dialogContext.tr('chat_delete_chat'),
          style: TextStyle(
            fontWeight: FontWeight.w800,
            color: dialogContext.textColor,
          ),
        ),
        content: Text(
          dialogContext.tr('chat_delete_chat_confirm'),
          style: TextStyle(color: dialogContext.muted, fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(
              dialogContext.tr('chat_cancel'),
              style: TextStyle(color: dialogContext.muted),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(
              dialogContext.tr('chat_delete'),
              style: const TextStyle(color: AppColors.red),
            ),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await chatStore.deleteChat(appState.userEmail, widget.peer.email);
    if (!mounted) return;
    Navigator.of(context).pop();
  }

  Future<void> _deleteMessage(ChatMessage message) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: dialogContext.card,
        title: Text(
          dialogContext.tr('chat_delete_message'),
          style: TextStyle(
            fontWeight: FontWeight.w800,
            color: dialogContext.textColor,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(
              dialogContext.tr('chat_cancel'),
              style: TextStyle(color: dialogContext.muted),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(
              dialogContext.tr('chat_delete'),
              style: const TextStyle(color: AppColors.red),
            ),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await chatStore.deleteMessage(
      appState.userEmail,
      widget.peer.email,
      message.id,
    );
  }

  @override
  Widget build(BuildContext context) {
    final me = appState.userEmail.toLowerCase();
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
              child: Row(
                children: [
                  CircleIconButton(
                    icon: CupertinoIcons.back,
                    onTap: () => Navigator.of(context).pop(),
                  ),
                  const SizedBox(width: 10),
                  Container(
                    width: 40,
                    height: 40,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [AppColors.gold, AppColors.red],
                      ),
                    ),
                    child: Text(
                      widget.peer.name.isNotEmpty
                          ? widget.peer.name[0].toUpperCase()
                          : '?',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.peer.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: context.textColor,
                          ),
                        ),
                        Text(
                          widget.peer.phone.isNotEmpty
                              ? widget.peer.phone
                              : widget.peer.email,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11.5,
                            color: context.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  CircleIconButton(
                    icon: CupertinoIcons.trash,
                    onTap: _deleteChat,
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListenableBuilder(
                listenable: chatStore,
                builder: (context, _) {
                  final messages = chatStore.messagesFor(me, widget.peer.email);
                  if (messages.isEmpty) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 32),
                        child: Text(
                          context.tr('chat_no_messages'),
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 13.5,
                            height: 1.35,
                            color: context.muted,
                          ),
                        ),
                      ),
                    );
                  }
                  return ListView.separated(
                    controller: _scrollController,
                    reverse: true,
                    padding: const EdgeInsets.fromLTRB(14, 8, 14, 12),
                    itemCount: messages.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final message = messages[messages.length - 1 - index];
                      final mine = message.from == me;
                      return Align(
                        alignment:
                            mine ? Alignment.centerRight : Alignment.centerLeft,
                        child: GestureDetector(
                          onLongPress: () => _deleteMessage(message),
                          child: Container(
                            constraints: BoxConstraints(
                              maxWidth: MediaQuery.of(context).size.width * 0.76,
                            ),
                            padding: const EdgeInsets.fromLTRB(13, 9, 13, 7),
                            decoration: BoxDecoration(
                              color: mine ? null : context.card2,
                              gradient: mine
                                  ? const LinearGradient(
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                      colors: [
                                        AppColors.red,
                                        AppColors.redDeep,
                                      ],
                                    )
                                  : null,
                              borderRadius: BorderRadius.only(
                                topLeft: const Radius.circular(18),
                                topRight: const Radius.circular(18),
                                bottomLeft: Radius.circular(mine ? 18 : 5),
                                bottomRight: Radius.circular(mine ? 5 : 18),
                              ),
                              border: mine
                                  ? null
                                  : Border.all(color: context.border),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  message.text,
                                  style: TextStyle(
                                    fontSize: 14,
                                    height: 1.3,
                                    color: mine
                                        ? Colors.white
                                        : context.textColor,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  '${_dayLabel(message.createdAt)} ${_timeLabel(message.createdAt)}',
                                  style: TextStyle(
                                    fontSize: 9.5,
                                    fontWeight: FontWeight.w600,
                                    color: mine
                                        ? Colors.white70
                                        : context.muted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 6, 12, 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      minLines: 1,
                      maxLines: 5,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _send(),
                      style: TextStyle(color: context.textColor, fontSize: 14),
                      cursorColor: AppColors.red,
                      decoration: InputDecoration(
                        hintText: context.tr('chat_hint'),
                        hintStyle:
                            TextStyle(color: context.muted, fontSize: 14),
                        filled: true,
                        fillColor: context.card,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 13,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(22),
                          borderSide: BorderSide(color: context.border),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(22),
                          borderSide:
                              const BorderSide(color: AppColors.red, width: 1.2),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: _send,
                    child: Container(
                      width: 46,
                      height: 46,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [AppColors.red, AppColors.redDeep],
                        ),
                      ),
                      child: const Icon(
                        Icons.send_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
