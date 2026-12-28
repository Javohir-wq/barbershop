import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../services/comments_store.dart';
import '../services/notification_store.dart';
import '../theme.dart';
import 'common.dart';

/// Card with a text field to write a comment / feedback. Works offline.
class FeedbackCard extends StatefulWidget {
  const FeedbackCard({super.key});

  @override
  State<FeedbackCard> createState() => _FeedbackCardState();
}

class _FeedbackCardState extends State<FeedbackCard> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final text = _controller.text.trim();
    final messenger = ScaffoldMessenger.of(context);
    if (text.isEmpty) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(context.tr('feedback_empty')),
          backgroundColor: AppColors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }
    final author = appState.userName.isNotEmpty ? appState.userName : 'you';
    await commentsStore.addFeedback(
      author: author,
      text: text,
      timeLabel: 'just_now',
    );
    if (!mounted) return;
    _controller.clear();
    FocusScope.of(context).unfocus();
    await notificationStore.add(
      titleKey: 'notif_feedback_title',
      bodyKey: 'notif_feedback_body',
      args: {'name': author, 'text': text},
    );
    if (!mounted) return;
    messenger.showSnackBar(
      SnackBar(
        content: Text(context.tr('feedback_sent')),
        backgroundColor: AppColors.red,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.card,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: context.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: context.softGold,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(Icons.rate_review_outlined,
                    color: AppColors.gold, size: 21),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.tr('feedback_title'),
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: context.textColor,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      context.tr('feedback_sub'),
                      style: TextStyle(fontSize: 12, color: context.muted),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _controller,
            maxLines: 3,
            minLines: 2,
            textInputAction: TextInputAction.newline,
            style: TextStyle(color: context.textColor, fontSize: 14),
            cursorColor: AppColors.red,
            decoration: InputDecoration(
              hintText: context.tr('feedback_hint'),
              hintStyle: TextStyle(color: context.muted, fontSize: 13),
              filled: true,
              fillColor: context.card2,
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(color: context.border),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: AppColors.red),
              ),
            ),
          ),
          const SizedBox(height: 12),
          RedButton(
            label: context.tr('feedback_send'),
            height: 48,
            showArrow: true,
            onTap: _send,
          ),
        ],
      ),
    );
  }
}
