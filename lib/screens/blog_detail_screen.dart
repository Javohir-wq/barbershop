import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../data.dart';
import '../services/comments_store.dart';
import '../services/notification_store.dart';
import '../theme.dart';
import '../widgets/common.dart';

class BlogDetailScreen extends StatefulWidget {
  const BlogDetailScreen({super.key, required this.blog});

  final BlogItem blog;

  @override
  State<BlogDetailScreen> createState() => _BlogDetailScreenState();
}

class _BlogDetailScreenState extends State<BlogDetailScreen> {
  final _commentController = TextEditingController();
  final _scrollController = ScrollController();
  bool _liked = false;

  @override
  void dispose() {
    _commentController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _sendComment() async {
    final text = _commentController.text.trim();
    if (text.isEmpty) return;
    final author = appState.userName.isNotEmpty ? appState.userName : 'you';
    await commentsStore.addComment(
      blogId: widget.blog.id,
      blogTitle: widget.blog.title,
      author: author,
      text: text,
      timeLabel: 'just_now',
    );
    if (!mounted) return;
    _commentController.clear();
    FocusScope.of(context).unfocus();
    final sent = context.tr('comment_sent');
    await notificationStore.add(
      titleKey: 'notif_comment_title',
      bodyKey: 'notif_comment_body',
      args: {'name': context.tr(widget.blog.title), 'text': text},
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(sent),
        backgroundColor: AppColors.red,
        behavior: SnackBarBehavior.floating,
      ),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final blog = widget.blog;
    return Scaffold(
      body: Column(
        children: [
          Expanded(
            child: ListenableBuilder(
              listenable: commentsStore,
              builder: (context, _) {
                final comments = commentsStore.commentsFor(blog.id);
                return ListView(
                  controller: _scrollController,
                  padding: EdgeInsets.zero,
                  children: [
                    Stack(
                      children: [
                        SizedBox(
                          height: 280,
                          width: double.infinity,
                          child: AppImage(path: blog.image),
                        ),
                        Positioned.fill(
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  Colors.black.withValues(alpha: 0.45),
                                  Colors.transparent,
                                  context.bg.withValues(alpha: 0.78),
                                  context.bg.withValues(alpha: 0.88),
                                ],
                                stops: const [0.0, 0.4, 0.9, 1.0],
                              ),
                            ),
                          ),
                        ),
                        Positioned(
                          top: MediaQuery.of(context).padding.top + 8,
                          left: 16,
                          child: CircleIconButton(
                            icon: CupertinoIcons.back,
                            background: Colors.black.withValues(alpha: 0.5),
                            iconColor: Colors.white,
                            onTap: () => Navigator.of(context).pop(),
                          ),
                        ),
                        Positioned(
                          top: MediaQuery.of(context).padding.top + 8,
                          right: 16,
                          child: CircleIconButton(
                            icon: _liked
                                ? Icons.favorite_rounded
                                : Icons.favorite_border_rounded,
                            background: Colors.black.withValues(alpha: 0.5),
                            iconColor: _liked ? AppColors.red : Colors.white,
                            onTap: () => setState(() => _liked = !_liked),
                          ),
                        ),
                      ],
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                                                      Text(
                            context.tr(blog.date),
                            style: TextStyle(fontSize: 12, color: context.muted),
                          ),
                          const SizedBox(height: 6),
                                                      Text(
                            context.tr(blog.title),
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              height: 1.2,
                              color: context.textColor,
                            ),
                          ),
                          const SizedBox(height: 12),
                                                      Text(
                            context.tr(blog.content),
                            style: TextStyle(
                              fontSize: 14,
                              height: 1.65,
                              color: context.muted,
                            ),
                          ),
                          const SizedBox(height: 22),
                          Text(
                            context.tr('comments_count',
                                namedArgs: {'count': '${comments.length}'}),
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: context.textColor,
                            ),
                          ),
                          const SizedBox(height: 12),
                          for (final comment in comments)
                            _CommentTile(comment: comment),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
          Container(
            decoration: BoxDecoration(
              color: context.card,
              border: Border(top: BorderSide(color: context.border)),
            ),
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
            child: SafeArea(
              top: false,
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _commentController,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _sendComment(),
                      style: TextStyle(color: context.textColor, fontSize: 14),
                      cursorColor: AppColors.red,
                      decoration: InputDecoration(
                        hintText: context.tr('comment_hint'),
                        hintStyle: TextStyle(color: context.muted, fontSize: 13),
                        filled: true,
                        fillColor: context.card2,
                        isDense: true,
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 13),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: BorderSide(color: context.border),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: const BorderSide(color: AppColors.red),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  GestureDetector(
                    onTap: _sendComment,
                    child: Container(
                      width: 46,
                      height: 46,
                      decoration: const BoxDecoration(
                        color: AppColors.red,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.send_rounded,
                          color: Colors.white, size: 20),
                    ),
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

class _CommentTile extends StatefulWidget {
  const _CommentTile({required this.comment});

  final CommentItem comment;

  @override
  State<_CommentTile> createState() => _CommentTileState();
}

class _CommentTileState extends State<_CommentTile> {
  bool _liked = false;

  @override
  Widget build(BuildContext context) {
    final comment = widget.comment;
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: context.card2,
            child: Text(
              comment.name.isNotEmpty ? comment.name[0].toUpperCase() : '?',
              style: TextStyle(
                color: context.textColor,
                fontWeight: FontWeight.w800,
                fontSize: 14,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.tr(comment.name),
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: context.textColor,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  context.tr(comment.text),
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.4,
                    color: context.muted,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Text(
                      context.tr(comment.time),
                      style: TextStyle(fontSize: 11, color: context.muted),
                    ),
                    const SizedBox(width: 12),
                    GestureDetector(
                      onTap: () => setState(() {
                        _liked = !_liked;
                        comment.likes += _liked ? 1 : -1;
                      }),
                      child: Row(
                        children: [
                          Icon(
                            _liked
                                ? Icons.favorite_rounded
                                : Icons.favorite_border_rounded,
                            size: 13,
                            color: _liked ? AppColors.red : context.muted,
                          ),
                          const SizedBox(width: 3),
                          Text(
                            '${comment.likes}',
                            style: TextStyle(fontSize: 11, color: context.muted),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
