import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../data.dart';
import '../services/comments_store.dart';
import '../services/contact_store.dart';
import '../services/schedule_store.dart';
import '../services/content_repo.dart';
import '../services/notification_store.dart';
import '../theme.dart';
import '../widgets/common.dart';

class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  int _tab = 0;

  void _snack(String text) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(text),
        backgroundColor: AppColors.red,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _editBanner([BannerItem? item]) async {
    final title = context.tr(item == null ? 'admin_add' : 'admin_edit');
    final result = await showModalBottomSheet<BannerItem>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _EditorSheet(
        title: title,
        child: _BannerForm(initial: item),
      ),
    );
    if (result == null || !mounted) return;
    await contentRepo.saveBanner(result);
    if (!mounted) return;
    _snack(context.tr('admin_saved'));
  }

  Future<void> _editService([ServiceItem? item]) async {
    final title = context.tr(item == null ? 'admin_add' : 'admin_edit');
    final result = await showModalBottomSheet<ServiceItem>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _EditorSheet(
        title: title,
        child: _ServiceForm(initial: item),
      ),
    );
    if (result == null || !mounted) return;
    await contentRepo.saveService(result);
    if (!mounted) return;
    if (item == null) {
      final serviceName = context.tr(result.name);
      await notificationStore.add(
        titleKey: 'notif_new_service_title',
        bodyKey: 'notif_new_service_body',
        args: {'name': serviceName},
      );
    }
    if (!mounted) return;
    _snack(context.tr('admin_saved'));
  }

  Future<void> _editBlog([BlogItem? item]) async {
    final title = context.tr(item == null ? 'admin_add' : 'admin_edit');
    final result = await showModalBottomSheet<BlogItem>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _EditorSheet(
        title: title,
        child: _BlogForm(initial: item),
      ),
    );
    if (result == null || !mounted) return;
    await contentRepo.saveBlog(result);
    if (!mounted) return;
    if (item == null) {
      final blogTitle = context.tr(result.title);
      await notificationStore.add(
        titleKey: 'notif_new_blog_title',
        bodyKey: 'notif_new_blog_body',
        args: {'name': blogTitle},
      );
    }
    if (!mounted) return;
    _snack(context.tr('admin_saved'));
  }

  Future<void> _editContact() async {
    final result = await showModalBottomSheet<ContactInfo>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _EditorSheet(
        title: context.tr('admin_edit'),
        child: _ContactForm(initial: contactStore.info),
      ),
    );
    if (result == null || !mounted) return;
    await contactStore.save(result);
    if (!mounted) return;
    _snack(context.tr('admin_saved'));
  }

  Future<void> _delete(String id) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: dialogContext.card,
        title: Text(
          context.tr('admin_delete_confirm'),
          style: TextStyle(color: dialogContext.textColor, fontSize: 17),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(
              context.tr('admin_cancel'),
              style: TextStyle(color: dialogContext.muted),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text(
              'OK',
              style: TextStyle(color: AppColors.red),
            ),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    if (_tab == 0) {
      await contentRepo.deleteBanner(id);
    } else if (_tab == 1) {
      await contentRepo.deleteService(id);
    } else if (_tab == 2) {
      await contentRepo.deleteBlog(id);
    } else if (_tab == 5) {
      await scheduleStore.removeSlot(id);
    }
    if (!mounted) return;
    _snack(context.tr('admin_deleted'));
  }

  Future<void> _deleteComment(String blogId, int index) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: dialogContext.card,
        title: Text(
          context.tr('admin_delete_confirm'),
          style: TextStyle(color: dialogContext.textColor, fontSize: 17),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(
              context.tr('admin_cancel'),
              style: TextStyle(color: dialogContext.muted),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text(
              'OK',
              style: TextStyle(color: AppColors.red),
            ),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    await commentsStore.removeComment(blogId, index);
    if (!mounted) return;
    _snack(context.tr('admin_deleted'));
  }

  void _add() {
    if (_tab == 0) {
      if (contentRepo.banners.length >= ContentRepo.maxBanners) {
        _snack(context.tr('admin_banner_limit'));
        return;
      }
      _editBanner();
    } else if (_tab == 1) {
      _editService();
    } else if (_tab == 2) {
      _editBlog();
    } else if (_tab == 5) {
      _addSlot();
    }
  }

  Future<void> _addSlot() async {
    final controller = TextEditingController();
    final result = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: dialogContext.card,
        title: Text(
          context.tr('admin_add_slot'),
          style: TextStyle(color: dialogContext.textColor, fontSize: 17),
        ),
        content: TextField(
          controller: controller,
          style: TextStyle(color: dialogContext.textColor, fontSize: 14),
          cursorColor: AppColors.red,
          decoration: _decoration(dialogContext, context.tr('field_time')),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(
              context.tr('admin_cancel'),
              style: TextStyle(color: dialogContext.muted),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, controller.text),
            child: const Text('OK', style: TextStyle(color: AppColors.red)),
          ),
        ],
      ),
    );
    if (result == null || result.trim().isEmpty) return;
    await scheduleStore.addSlot(result);
    if (!mounted) return;
    _snack(context.tr('admin_saved'));
  }

  @override
  Widget build(BuildContext context) {
    if (!appState.isAdmin) {
      return Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              ScreenHeader(
                title: context.tr('admin_title'),
                onBack: Navigator.canPop(context)
                    ? () => Navigator.of(context).pop()
                    : null,
              ),
              Expanded(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 34),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 76,
                          height: 76,
                          decoration: BoxDecoration(
                            color: context.softRed,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: AppColors.red.withValues(alpha: 0.28),
                            ),
                          ),
                          child: const Icon(Icons.lock_rounded,
                              color: AppColors.red, size: 32),
                        ),
                        const SizedBox(height: 18),
                        Text(
                          context.tr('admin_no_access'),
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                            color: context.textColor,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          context.tr('admin_no_access_sub'),
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 13,
                            height: 1.45,
                            color: context.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            ScreenHeader(
              title: context.tr('admin_title'),
              onBack: () => Navigator.of(context).pop(),
              trailing: CircleIconButton(
                icon: Icons.add_rounded,
                onTap: _add,
              ),
            ),
            Expanded(
              child: ListenableBuilder(
                listenable: Listenable.merge([
                  contentRepo,
                  scheduleStore,
                  contactStore,
                  commentsStore,
                ]),
                builder: (context, _) {
                  final counts = [
                    contentRepo.banners.length,
                    contentRepo.services.length,
                    contentRepo.blogs.length,
                    commentsStore.allComments.length,
                    1,
                    scheduleStore.slots.length,
                  ];
                  return Column(
                    children: [
                      const _AdminHero(),
                      const SizedBox(height: 14),
                      SizedBox(
                        height: 44,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          itemCount: _tabs.length,
                          separatorBuilder: (_, _) => const SizedBox(width: 8),
                          itemBuilder: (context, i) {
                            final tab = _tabs[i];
                            final selected = _tab == i;
                            return GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: () => setState(() => _tab = i),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 180),
                                curve: Curves.easeOut,
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 12),
                                decoration: BoxDecoration(
                                  color:
                                      selected ? AppColors.red : context.card,
                                  borderRadius: BorderRadius.circular(15),
                                  border: Border.all(
                                    color: selected
                                        ? AppColors.red
                                        : context.border,
                                  ),
                                  boxShadow: selected
                                      ? [
                                          BoxShadow(
                                            color: AppColors.red
                                                .withValues(alpha: 0.30),
                                            blurRadius: 12,
                                            offset: const Offset(0, 4),
                                          ),
                                        ]
                                      : null,
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      tab.icon,
                                      size: 17,
                                      color: selected
                                          ? Colors.white
                                          : context.muted,
                                    ),
                                    const SizedBox(width: 7),
                                    Text(
                                      context.tr(tab.key),
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w700,
                                        color: selected
                                            ? Colors.white
                                            : context.textColor,
                                      ),
                                    ),
                                    const SizedBox(width: 7),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 7, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: selected
                                            ? Colors.white
                                                .withValues(alpha: 0.22)
                                            : context.softRed,
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Text(
                                        '${counts[i]}',
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w800,
                                          color: selected
                                              ? Colors.white
                                              : AppColors.red,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 12),
                      Expanded(child: _buildList(context)),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  static const List<({IconData icon, String key})> _tabs = [
    (icon: Icons.view_carousel_rounded, key: 'admin_tab_banners'),
    (icon: Icons.content_cut_rounded, key: 'admin_tab_services'),
    (icon: Icons.article_rounded, key: 'admin_tab_blogs'),
    (icon: Icons.rate_review_rounded, key: 'admin_tab_comments'),
    (icon: Icons.contact_phone_rounded, key: 'admin_tab_contact'),
    (icon: Icons.event_available_rounded, key: 'admin_tab_schedule'),
  ];

  Widget _buildList(BuildContext context) {
    final Widget list;
    if (_tab == 0) {
      list = ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        itemCount: contentRepo.banners.length,
        itemBuilder: (context, i) {
          final item = contentRepo.banners[i];
          return _AdminTile(
            image: item.image,
            title: context.tr(item.title),
            subtitle: context.tr(item.accent),
            onEdit: () => _editBanner(item),
            onDelete: () => _delete(item.id),
          );
        },
      );
    } else if (_tab == 1) {
      list = ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        itemCount: contentRepo.services.length,
        itemBuilder: (context, i) {
          final item = contentRepo.services[i];
          return _AdminTile(
            image: item.image,
            title: context.tr(item.name),
            subtitle: item.priceLabel,
            onEdit: () => _editService(item),
            onDelete: () => _delete(item.id),
          );
        },
      );
    } else if (_tab == 2) {
      list = ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        itemCount: contentRepo.blogs.length,
        itemBuilder: (context, i) {
          final item = contentRepo.blogs[i];
          return _AdminTile(
            image: item.image,
            title: context.tr(item.title),
            subtitle: context.tr(item.date),
            onEdit: () => _editBlog(item),
            onDelete: () => _delete(item.id),
          );
        },
      );
    } else if (_tab == 5) {
      list = ListenableBuilder(
        listenable: scheduleStore,
        builder: (context, _) {
          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            itemCount: scheduleStore.slots.length,
            itemBuilder: (context, i) {
              final slot = scheduleStore.slots[i];
              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: context.card,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: context.border),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 54,
                      height: 54,
                      decoration: BoxDecoration(
                        color: AppColors.red.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      alignment: Alignment.center,
                      child: Icon(Icons.access_time_rounded,
                          color: AppColors.red, size: 26),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        slot,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: context.textColor,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.delete_outline_rounded,
                          size: 20, color: context.muted),
                      onPressed: () => _delete(slot),
                    ),
                  ],
                ),
              );
            },
          );
        },
      );
    } else if (_tab == 4) {
      list = ListenableBuilder(
        listenable: contactStore,
        builder: (context, _) {
          final info = contactStore.info;
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            children: [
              _AdminTile(
                icon: Icons.contact_phone_rounded,
                title: info.phone,
                subtitle: info.email,
                onEdit: _editContact,
                onDelete: null,
              ),
            ],
          );
        },
      );
    } else {
      final comments = commentsStore.allComments;
      list = ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        itemCount: comments.length,
        itemBuilder: (context, i) {
          final entry = comments[i];
          final comment = entry.comment;
          var title = entry.blogId;
          if (entry.blogId == 'feedback') {
            title = context.tr('feedback_title');
          } else {
            for (final blog in contentRepo.blogs) {
              if (blog.id == entry.blogId) {
                title = context.tr(blog.title);
                break;
              }
            }
          }
          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: context.card,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: context.border.withValues(alpha: 0.7)),
            ),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: context.softRed,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(Icons.rate_review_rounded,
                      color: AppColors.red, size: 22),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.tr(comment.name),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: context.textColor,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        context.tr(comment.text),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 12, color: context.muted),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: AppColors.red,
                        ),
                      ),
                    ],
                  ),
                ),
                _TileAction(
                  icon: Icons.delete_outline_rounded,
                  color: context.muted,
                  background: context.card2,
                  onTap: () => _deleteComment(entry.blogId, i),
                ),
              ],
            ),
          );
        },
      );
    }
    final count = _tab == 0
        ? contentRepo.banners.length
        : _tab == 1
            ? contentRepo.services.length
            : _tab == 2
                ? contentRepo.blogs.length
                : _tab == 3
                    ? commentsStore.allComments.length
                    : _tab == 5
                        ? scheduleStore.slots.length
                        : 1;
    if (count == 0) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 68,
              height: 68,
              decoration: BoxDecoration(
                color: context.card,
                shape: BoxShape.circle,
                border: Border.all(color: context.border),
              ),
              child: Icon(Icons.inbox_rounded,
                  color: context.muted, size: 30),
            ),
            const SizedBox(height: 14),
            Text(
              context.tr('admin_empty'),
              style: TextStyle(color: context.muted, fontSize: 14),
            ),
          ],
        ),
      );
    }
    return list;
  }
}

class _AdminHero extends StatelessWidget {
  const _AdminHero();

  @override
  Widget build(BuildContext context) {
    final online = ContentRepo.firebaseReady;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppColors.red, AppColors.redDeep],
          ),
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: AppColors.red
                  .withValues(alpha: context.isDark ? 0.30 : 0.22),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              right: -36,
              top: -46,
              child: Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.10),
                ),
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(15),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.25),
                        ),
                      ),
                      child: const Icon(Icons.workspace_premium_rounded,
                          color: Colors.white, size: 24),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            context.tr('profile_admin').toUpperCase(),
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.2,
                              color: Colors.white.withValues(alpha: 0.82),
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            appState.userEmail,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: online
                              ? const Color(0xFF4ADE80)
                              : const Color(0xFFFBBF24),
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        context.tr(online
                            ? 'admin_status_online'
                            : 'admin_status_local'),
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _TileAction extends StatelessWidget {
  const _TileAction({
    required this.icon,
    required this.color,
    required this.background,
    required this.onTap,
  });

  final IconData icon;
  final Color color;
  final Color background;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: background,
          shape: BoxShape.circle,
        ),
        child: Icon(icon, size: 18, color: color),
      ),
    );
  }
}

class _AdminTile extends StatelessWidget {
  const _AdminTile({
    this.image,
    this.icon,
    required this.title,
    required this.subtitle,
    required this.onEdit,
    this.onDelete,
  });

  final String? image;
  final IconData? icon;
  final String title;
  final String subtitle;
  final VoidCallback onEdit;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: context.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: context.border.withValues(alpha: 0.7)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: context.isDark ? 0.28 : 0.05),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: SizedBox(
              width: 58,
              height: 58,
              child: image != null
                  ? AppImage(path: image!)
                  : Container(
                      color: context.softRed,
                      alignment: Alignment.center,
                      child: Icon(icon ?? Icons.info_outline_rounded,
                          color: AppColors.red, size: 26),
                    ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w800,
                    color: context.textColor,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 12, color: context.muted),
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          _TileAction(
            icon: Icons.edit_rounded,
            color: AppColors.red,
            background: context.softRed,
            onTap: onEdit,
          ),
          if (onDelete != null) ...[
            const SizedBox(width: 6),
            _TileAction(
              icon: Icons.delete_outline_rounded,
              color: context.muted,
              background: context.card2,
              onTap: onDelete!,
            ),
          ],
        ],
      ),
    );
  }
}

class _EditorSheet extends StatelessWidget {
  const _EditorSheet({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.88,
      ),
      decoration: BoxDecoration(
        color: context.card,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: EdgeInsets.fromLTRB(
        20,
        12,
        20,
        20 + MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: context.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: context.textColor,
              ),
            ),
            const SizedBox(height: 16),
            child,
          ],
        ),
      ),
    );
  }
}

InputDecoration _decoration(BuildContext context, String hint) {
  return InputDecoration(
    hintText: hint,
    hintStyle: TextStyle(color: context.muted, fontSize: 13),
    filled: true,
    fillColor: context.card2,
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: context.border),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: AppColors.red),
    ),
  );
}

class _FormField extends StatelessWidget {
  const _FormField({
    required this.controller,
    required this.label,
    this.maxLines = 1,
    this.keyboardType,
  });

  final TextEditingController controller;
  final String label;
  final int maxLines;
  final TextInputType? keyboardType;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: context.textColor,
            ),
          ),
          const SizedBox(height: 6),
          TextField(
            controller: controller,
            maxLines: maxLines,
            keyboardType: keyboardType,
            style: TextStyle(color: context.textColor, fontSize: 14),
            cursorColor: AppColors.red,
            decoration: _decoration(context, label),
          ),
        ],
      ),
    );
  }
}

class _ImagePicker extends StatelessWidget {
  const _ImagePicker({
    required this.value,
    required this.urlController,
    required this.onChanged,
  });

  final String value;
  final TextEditingController urlController;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.tr('field_image'),
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: context.textColor,
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 64,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: assetImages.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, i) {
                final img = assetImages[i];
                final selected = value == img;
                return GestureDetector(
                  onTap: () => onChanged(img),
                  child: Container(
                    width: 64,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: selected ? AppColors.red : context.border,
                        width: selected ? 2 : 1,
                      ),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: AppImage(path: img),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: urlController,
            onChanged: (v) => onChanged(v.trim().startsWith('http') ? v.trim() : ''),
            style: TextStyle(color: context.textColor, fontSize: 13),
            cursorColor: AppColors.red,
            decoration: _decoration(context, context.tr('field_image_url')),
          ),
        ],
      ),
    );
  }
}

class _BannerForm extends StatefulWidget {
  const _BannerForm({this.initial});

  final BannerItem? initial;

  @override
  State<_BannerForm> createState() => _BannerFormState();
}

class _BannerFormState extends State<_BannerForm> {
  late final _title = TextEditingController(text: widget.initial?.title ?? '');
  late final _accent =
      TextEditingController(text: widget.initial?.accent ?? '');
  late final _url = TextEditingController();
  late String _image = widget.initial?.image ?? assetImages.first;

  @override
  void dispose() {
    _title.dispose();
    _accent.dispose();
    _url.dispose();
    super.dispose();
  }

  void _save() {
    if (_title.text.trim().isEmpty ||
        _accent.text.trim().isEmpty ||
        _image.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.tr('field_required'))),
      );
      return;
    }
    Navigator.pop(
      context,
      BannerItem(
        id: widget.initial?.id ??
            'b_${DateTime.now().microsecondsSinceEpoch}',
        title: _title.text.trim(),
        accent: _accent.text.trim(),
        image: _image,
        serviceId: widget.initial?.serviceId ?? '',
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _FormField(controller: _title, label: context.tr('field_title')),
        _FormField(controller: _accent, label: context.tr('field_subtitle')),
        _ImagePicker(
          value: _image,
          urlController: _url,
          onChanged: (v) => setState(() {
            if (v.isNotEmpty) _image = v;
          }),
        ),
        const SizedBox(height: 6),
        RedButton(label: context.tr('admin_save'), onTap: _save),
      ],
    );
  }
}

class _ServiceForm extends StatefulWidget {
  const _ServiceForm({this.initial});

  final ServiceItem? initial;

  @override
  State<_ServiceForm> createState() => _ServiceFormState();
}

class _ServiceFormState extends State<_ServiceForm> {
  late final _name = TextEditingController(text: widget.initial?.name ?? '');
  late final _price = TextEditingController(
    text: widget.initial == null ? '' : '${widget.initial!.price}',
  );
  late final _desc =
      TextEditingController(text: widget.initial?.description ?? '');
  late final _url = TextEditingController();
  late String _image = widget.initial?.image ?? assetImages.first;

  @override
  void dispose() {
    _name.dispose();
    _price.dispose();
    _desc.dispose();
    _url.dispose();
    super.dispose();
  }

  void _save() {
    final price = int.tryParse(_price.text.replaceAll(' ', ''));
    if (_name.text.trim().isEmpty ||
        _desc.text.trim().isEmpty ||
        _image.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.tr('field_required'))),
      );
      return;
    }
    if (price == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.tr('field_price_invalid'))),
      );
      return;
    }
    Navigator.pop(
      context,
      ServiceItem(
        id: widget.initial?.id ??
            's_${DateTime.now().microsecondsSinceEpoch}',
        name: _name.text.trim(),
        price: price,
        image: _image,
        description: _desc.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _FormField(controller: _name, label: context.tr('field_name')),
        _FormField(
          controller: _price,
          label: context.tr('field_price'),
          keyboardType: TextInputType.number,
        ),
        _FormField(
          controller: _desc,
          label: context.tr('field_description'),
          maxLines: 3,
        ),
        _ImagePicker(
          value: _image,
          urlController: _url,
          onChanged: (v) => setState(() {
            if (v.isNotEmpty) _image = v;
          }),
        ),
        const SizedBox(height: 6),
        RedButton(label: context.tr('admin_save'), onTap: _save),
      ],
    );
  }
}

class _BlogForm extends StatefulWidget {
  const _BlogForm({this.initial});

  final BlogItem? initial;

  @override
  State<_BlogForm> createState() => _BlogFormState();
}

class _BlogFormState extends State<_BlogForm> {
  late final _title = TextEditingController(text: widget.initial?.title ?? '');
  late final _date = TextEditingController(text: widget.initial?.date ?? '');
  late final _excerpt =
      TextEditingController(text: widget.initial?.excerpt ?? '');
  late final _content =
      TextEditingController(text: widget.initial?.content ?? '');
  late final _url = TextEditingController();
  late String _image = widget.initial?.image ?? assetImages.first;

  @override
  void dispose() {
    _title.dispose();
    _date.dispose();
    _excerpt.dispose();
    _content.dispose();
    _url.dispose();
    super.dispose();
  }

  void _save() {
    if (_title.text.trim().isEmpty ||
        _date.text.trim().isEmpty ||
        _excerpt.text.trim().isEmpty ||
        _content.text.trim().isEmpty ||
        _image.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.tr('field_required'))),
      );
      return;
    }
    final parts = _date.text.trim().split(RegExp(r'\s+'));
    var day = parts.isNotEmpty ? parts.first : '';
    if (int.tryParse(day) != null) day = day.padLeft(2, '0');
    final month = parts.length > 1 ? parts[1] : '';
    Navigator.pop(
      context,
      BlogItem(
        id: widget.initial?.id ??
            'bl_${DateTime.now().microsecondsSinceEpoch}',
        title: _title.text.trim(),
        day: day,
        month: month.length > 3 ? month.substring(0, 3) : month,
        date: _date.text.trim(),
        image: _image,
        excerpt: _excerpt.text.trim(),
        content: _content.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _FormField(controller: _title, label: context.tr('field_title')),
        _FormField(controller: _date, label: context.tr('field_date')),
        _FormField(
          controller: _excerpt,
          label: context.tr('field_excerpt'),
          maxLines: 2,
        ),
        _FormField(
          controller: _content,
          label: context.tr('field_content'),
          maxLines: 5,
        ),
        _ImagePicker(
          value: _image,
          urlController: _url,
          onChanged: (v) => setState(() {
            if (v.isNotEmpty) _image = v;
          }),
        ),
        const SizedBox(height: 6),
        RedButton(label: context.tr('admin_save'), onTap: _save),
      ],
    );
  }
}

class _ContactForm extends StatefulWidget {
  const _ContactForm({this.initial});

  final ContactInfo? initial;

  @override
  State<_ContactForm> createState() => _ContactFormState();
}

class _ContactFormState extends State<_ContactForm> {
  late final _phone =
      TextEditingController(text: widget.initial?.phone ?? '');
  late final _email =
      TextEditingController(text: widget.initial?.email ?? '');
  late final _address =
      TextEditingController(text: widget.initial?.address ?? '');
  late final _map =
      TextEditingController(text: widget.initial?.mapQuery ?? '');
  late final _telegram =
      TextEditingController(text: widget.initial?.telegram ?? '');
  late final _instagram =
      TextEditingController(text: widget.initial?.instagram ?? '');
  late final _youtube =
      TextEditingController(text: widget.initial?.youtube ?? '');
  late final _tiktok =
      TextEditingController(text: widget.initial?.tiktok ?? '');

  @override
  void dispose() {
    _phone.dispose();
    _email.dispose();
    _address.dispose();
    _map.dispose();
    _telegram.dispose();
    _instagram.dispose();
    _youtube.dispose();
    _tiktok.dispose();
    super.dispose();
  }

  void _save() {
    if (_phone.text.trim().isEmpty ||
        _email.text.trim().isEmpty ||
        _address.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.tr('field_required'))),
      );
      return;
    }
    Navigator.pop(
      context,
      ContactInfo(
        phone: _phone.text.trim(),
        email: _email.text.trim(),
        address: _address.text.trim(),
        mapQuery: _map.text.trim().isEmpty
            ? _address.text.trim()
            : _map.text.trim(),
        telegram: _telegram.text.trim(),
        instagram: _instagram.text.trim(),
        youtube: _youtube.text.trim(),
        tiktok: _tiktok.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _FormField(controller: _phone, label: context.tr('field_phone')),
        _FormField(controller: _email, label: context.tr('field_email')),
        _FormField(controller: _address, label: context.tr('field_address')),
        _FormField(controller: _map, label: context.tr('field_map')),
        _FormField(controller: _telegram, label: context.tr('field_telegram')),
        _FormField(controller: _instagram, label: context.tr('field_instagram')),
        _FormField(controller: _youtube, label: context.tr('field_youtube')),
        _FormField(controller: _tiktok, label: context.tr('field_tiktok')),
        const SizedBox(height: 6),
        RedButton(label: context.tr('admin_save'), onTap: _save),
      ],
    );
  }
}
