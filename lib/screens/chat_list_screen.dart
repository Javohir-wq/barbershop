import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../services/auth_service.dart';
import '../services/chat_store.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'chat_room_screen.dart';

String _two(int v) => v.toString().padLeft(2, '0');

String _shortTime(DateTime d) =>
    '${_two(d.day)}.${_two(d.month)} ${_two(d.hour)}:${_two(d.minute)}';

class ChatListScreen extends StatefulWidget {
  const ChatListScreen({super.key});

  @override
  State<ChatListScreen> createState() => _ChatListScreenState();
}

class _ChatListScreenState extends State<ChatListScreen> {
  List<ChatUser>? _users;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final users = await AuthService().chatUsers();
    if (!mounted) return;
    setState(() => _users = users);
  }

  Future<void> _openChat(ChatUser user) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ChatRoomScreen(peer: user),
      ),
    );
    if (mounted) _load();
  }

  @override
  Widget build(BuildContext context) {
    final users = _users;
    return SafeArea(
      bottom: false,
      child: Column(
        children: [
          ScreenHeader(
            title: context.tr('chat_title'),
            trailing: CircleIconButton(
              icon: CupertinoIcons.refresh,
              onTap: _load,
            ),
          ),
          Expanded(
            child: users == null
                ? const Center(child: CircularProgressIndicator(strokeWidth: 2.5))
                : ListenableBuilder(
                    listenable: chatStore,
                    builder: (context, _) {
                      if (users.isEmpty) {
                        return Center(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 32),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 78,
                                  height: 78,
                                  decoration: BoxDecoration(
                                    color: context.card,
                                    shape: BoxShape.circle,
                                    border: Border.all(color: context.border),
                                  ),
                                  child: Icon(
                                    CupertinoIcons.chat_bubble_2,
                                    size: 34,
                                    color: context.muted,
                                  ),
                                ),
                                const SizedBox(height: 14),
                                Text(
                                  context.tr('chat_empty'),
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    height: 1.35,
                                    color: context.muted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }
                      final me = appState.userEmail;
                      return ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 6, 16, 24),
                        itemCount: users.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 8),
                        itemBuilder: (context, i) {
                          final user = users[i];
                          final last = chatStore.lastMessage(me, user.email);
                          return GestureDetector(
                            onTap: () => _openChat(user),
                            behavior: HitTestBehavior.opaque,
                            child: Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: context.card,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: context.border),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 48,
                                    height: 48,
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
                                      user.name.isNotEmpty
                                          ? user.name[0].toUpperCase()
                                          : '?',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 19,
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          user.name,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 15,
                                            fontWeight: FontWeight.w800,
                                            color: context.textColor,
                                          ),
                                        ),
                                        const SizedBox(height: 3),
                                        Text(
                                          last == null
                                              ? (user.phone.isNotEmpty
                                                  ? user.phone
                                                  : user.email)
                                              : last.text,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 12.5,
                                            color: context.muted,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  if (last != null) ...[
                                    const SizedBox(width: 8),
                                    Text(
                                      _shortTime(last.createdAt),
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        color: context.muted,
                                      ),
                                    ),
                                  ],
                                  const SizedBox(width: 6),
                                  Icon(
                                    CupertinoIcons.chevron_right,
                                    size: 16,
                                    color: context.muted,
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
