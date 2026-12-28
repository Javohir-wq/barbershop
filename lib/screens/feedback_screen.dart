import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../services/comments_store.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/feedback_card.dart';

class FeedbackScreen extends StatelessWidget {
  const FeedbackScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            ScreenHeader(
              title: context.tr('feedback_title'),
              onBack: () => Navigator.of(context).pop(),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                children: [
                  const FeedbackCard(),
                  const SizedBox(height: 18),
                  ListenableBuilder(
                    listenable: commentsStore,
                    builder: (context, _) {
                      final items = commentsStore.feedbackComments();
                      if (items.isEmpty) return const SizedBox.shrink();
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            context.tr('feedback_recent'),
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: context.textColor,
                            ),
                          ),
                          const SizedBox(height: 10),
                          for (final item in items.reversed)
                            Container(
                              margin: const EdgeInsets.only(bottom: 10),
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: context.card,
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(color: context.border),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      const Icon(Icons.person_outline_rounded,
                                          size: 16, color: AppColors.red),
                                      const SizedBox(width: 6),
                                      Expanded(
                                        child: Text(
                                          context.tr(item.name),
                                          style: TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w700,
                                            color: context.textColor,
                                          ),
                                        ),
                                      ),
                                      Text(
                                        context.tr(item.time),
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: context.muted,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    context.tr(item.text),
                                    style: TextStyle(
                                      fontSize: 14,
                                      height: 1.4,
                                      color: context.textColor,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      );
                    },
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
