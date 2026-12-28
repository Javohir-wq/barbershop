import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../services/notification_store.dart';
import '../theme.dart';
import '../widgets/common.dart';

String _two(int v) => v.toString().padLeft(2, '0');

String _dateLabel(DateTime d) =>
    '${_two(d.day)}.${_two(d.month)}.${d.year} ${_two(d.hour)}:${_two(d.minute)}';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      notificationStore.markAllRead();
    });
  }

  IconData _iconFor(String titleKey) {
    if (titleKey == 'notif_booking_title') return Icons.event_available_rounded;
    if (titleKey == 'notif_new_service_title') return Icons.content_cut_rounded;
    if (titleKey == 'notif_comment_title' ||
        titleKey == 'notif_feedback_title') {
      return Icons.rate_review_rounded;
    }
    return Icons.article_outlined;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            ScreenHeader(
              title: context.tr('notif_title'),
              onBack: () => Navigator.of(context).pop(),
              trailing: ListenableBuilder(
                listenable: notificationStore,
                builder: (context, _) {
                  if (notificationStore.items.isEmpty) {
                    return const SizedBox.shrink();
                  }
                  return CircleIconButton(
                    icon: CupertinoIcons.trash,
                    onTap: notificationStore.clear,
                  );
                },
              ),
            ),
            Expanded(
              child: ListenableBuilder(
                listenable: notificationStore,
                builder: (context, _) {
                  final items = notificationStore.items;
                  if (items.isEmpty) {
                    return Center(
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
                              CupertinoIcons.bell,
                              size: 34,
                              color: context.muted,
                            ),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            context.tr('notif_empty'),
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: context.muted,
                            ),
                          ),
                        ],
                      ),
                    );
                  }
                  return ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 6, 16, 24),
                    itemCount: items.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, i) {
                      final item = items[i];
                      return Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: context.card,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: item.read
                                ? context.border
                                : AppColors.red.withValues(alpha: 0.5),
                          ),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 42,
                              height: 42,
                              decoration: BoxDecoration(
                                color: context.softGold,
                                borderRadius: BorderRadius.circular(13),
                              ),
                              child: Icon(
                                _iconFor(item.titleKey),
                                size: 20,
                                color: AppColors.gold,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    context.tr(
                                      item.titleKey,
                                      namedArgs: item.args,
                                    ),
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w800,
                                      color: context.textColor,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    context.tr(
                                      item.bodyKey,
                                      namedArgs: item.args,
                                    ),
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      height: 1.3,
                                      color: context.muted,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    _dateLabel(item.createdAt),
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: context.muted.withValues(
                                        alpha: 0.8,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (!item.read)
                              Container(
                                margin: const EdgeInsets.only(left: 8, top: 4),
                                width: 8,
                                height: 8,
                                decoration: const BoxDecoration(
                                  color: AppColors.red,
                                  shape: BoxShape.circle,
                                ),
                              ),
                          ],
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
