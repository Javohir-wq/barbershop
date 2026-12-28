import 'package:cupertino_ui/cupertino_ui.dart'
    show CupertinoIcons, CupertinoSwitch;
import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../data.dart';
import '../services/auth_service.dart';
import '../services/navigation.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'admin_screen.dart';
import 'feedback_screen.dart';
import 'login_screen.dart';
import 'my_bookings_screen.dart';
import 'my_comments_screen.dart';
import 'settings_screen.dart';
import 'sheets.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  void _logout(BuildContext context) {
    appState.signOut();
    pushPage(context, (_) => const LoginScreen(), clear: true);
  }

  void _editName(BuildContext context) {
    final controller = TextEditingController(text: appState.userName);
    final messenger = ScaffoldMessenger.of(context);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(sheetContext).viewInsets.bottom,
          ),
          child: Container(
            decoration: BoxDecoration(
              color: sheetContext.card,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            ),
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 22),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: sheetContext.border,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  sheetContext.tr('profile_edit_name'),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: sheetContext.textColor,
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: controller,
                  style: TextStyle(color: sheetContext.textColor, fontSize: 14),
                  cursorColor: AppColors.red,
                  decoration: authFieldDecoration(
                    sheetContext,
                    hint: sheetContext.tr('name_hint'),
                    icon: Icons.person_outline_rounded,
                  ),
                ),
                const SizedBox(height: 16),
                RedButton(
                  label: sheetContext.tr('save'),
                  onTap: () async {
                    final newName = controller.text.trim();
                    if (newName.isEmpty) return;
                    await AuthService().updateName(newName);
                    if (!sheetContext.mounted) return;
                    Navigator.pop(sheetContext);
                    messenger.showSnackBar(
                      SnackBar(
                        content: Text('profile_name_updated'.tr()),
                        backgroundColor: AppColors.red,
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _editPhoto(BuildContext context) {
    final urlController = TextEditingController();
    String selected = appState.profileImage;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            return Container(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(ctx).size.height * 0.85,
              ),
              decoration: BoxDecoration(
                color: ctx.card,
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(28)),
              ),
              padding: EdgeInsets.fromLTRB(
                20,
                12,
                20,
                20 + MediaQuery.of(ctx).viewInsets.bottom,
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
                          color: ctx.border,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      ctx.tr('profile_photo_title'),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: ctx.textColor,
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      height: 64,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: assetImages.length,
                        separatorBuilder: (_, _) => const SizedBox(width: 8),
                        itemBuilder: (_, i) {
                          final img = assetImages[i];
                          final sel = selected == img;
                          return GestureDetector(
                            onTap: () => setSheetState(() => selected = img),
                            child: Container(
                              width: 64,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: sel ? AppColors.red : ctx.border,
                                  width: sel ? 2 : 1,
                                ),
                              ),
                              clipBehavior: Clip.antiAlias,
                              child: AppImage(path: img),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: urlController,
                      onChanged: (v) {
                        final t = v.trim();
                        if (t.startsWith('http')) {
                          setSheetState(() => selected = t);
                        }
                      },
                      style: TextStyle(color: ctx.textColor, fontSize: 13),
                      cursorColor: AppColors.red,
                      decoration: InputDecoration(
                        hintText: ctx.tr('field_image_url'),
                        hintStyle:
                            TextStyle(color: ctx.muted, fontSize: 13),
                        filled: true,
                        fillColor: ctx.card2,
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 13),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide(color: ctx.border),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: const BorderSide(color: AppColors.red),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    RedButton(
                      label: ctx.tr('admin_save'),
                      onTap: () {
                        appState.setProfileImage(selected);
                        Navigator.pop(sheetContext);
                      },
                    ),
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: () {
                        appState.setProfileImage('');
                        Navigator.pop(sheetContext);
                      },
                      child: Text(
                        ctx.tr('remove_photo'),
                        style: const TextStyle(color: AppColors.red),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: ListenableBuilder(
        listenable: appState,
        builder: (context, _) {
          final name = appState.userName.isEmpty
              ? context.tr('guest')
              : appState.userName;
          final role =
              appState.isAdmin ? context.tr('profile_admin') : context.tr('profile_user');
          final currentLang = languages
                  .where((l) => l.code == appState.localeCode)
                  .firstOrNull ??
              languages.first;

          return Column(
            children: [
              ScreenHeader(
                title: context.tr('nav_profile'),
                onBack: Navigator.canPop(context)
                    ? () => Navigator.of(context).pop()
                    : null,
              ),
              Expanded(
                child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              Center(
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      width: 108,
                      height: 108,
                      padding: const EdgeInsets.all(3),
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [AppColors.gold, AppColors.red],
                        ),
                      ),
                      child: Container(
                        decoration: BoxDecoration(
                          color: context.card2,
                          shape: BoxShape.circle,
                          border: Border.all(color: context.card, width: 2.5),
                        ),
                        clipBehavior: Clip.antiAlias,
                        alignment: Alignment.center,
                        child: appState.profileImage.isNotEmpty
                            ? AppImage(
                                path: appState.profileImage,
                                fit: BoxFit.cover,
                                width: 96,
                                height: 96,
                              )
                            : Text(
                                name.isNotEmpty ? name[0].toUpperCase() : '?',
                                style: TextStyle(
                                  fontSize: 34,
                                  fontWeight: FontWeight.w900,
                                  color: context.textColor,
                                ),
                              ),
                      ),
                    ),
                    Positioned(
                      right: -2,
                      bottom: -2,
                      child: GestureDetector(
                        onTap: () => _editPhoto(context),
                        child: Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [AppColors.red, AppColors.redDeep],
                            ),
                            shape: BoxShape.circle,
                            border: Border.all(color: context.card, width: 2),
                          ),
                          child: const Icon(Icons.camera_alt_rounded,
                              color: Colors.white, size: 18),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              GestureDetector(
                onTap: () => _editName(context),
                behavior: HitTestBehavior.opaque,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Flexible(
                      child: Text(
                        name,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.w900,
                          color: context.textColor,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Icon(
                      Icons.edit_outlined,
                      size: 18,
                      color: AppColors.gold,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 6),
              Center(
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                  decoration: BoxDecoration(
                    color: context.softGold,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: AppColors.gold.withValues(alpha: 0.35),
                    ),
                  ),
                  child: Text(
                    role,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: context.gold,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 22),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  color: context.card,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: context.border),
                ),
                child: Column(
                  children: [
                    _MenuTile(
                      icon: Icons.calendar_today_rounded,
                      title: context.tr('menu_bookings'),
                      onTap: () =>
                          pushPage(context, (_) => const MyBookingsScreen()),
                    ),
                    _MenuTile(
                      icon: Icons.chat_bubble_outline_rounded,
                      title: context.tr('menu_comments'),
                      onTap: () =>
                          pushPage(context, (_) => const MyCommentsScreen()),
                    ),
                    _MenuTile(
                      icon: Icons.rate_review_outlined,
                      title: context.tr('feedback_title'),
                      onTap: () =>
                          pushPage(context, (_) => const FeedbackScreen()),
                    ),
                    _MenuTile(
                      icon: Icons.settings_outlined,
                      title: context.tr('menu_settings'),
                      onTap: () =>
                          pushPage(context, (_) => const SettingsScreen()),
                    ),
                    _MenuTile(
                      icon: Icons.language_rounded,
                      title: context.tr('menu_language'),
                      trailing: Text(
                        currentLang.label,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: context.muted,
                        ),
                      ),
                      onTap: () => showLanguageSheet(context),
                    ),
                    _MenuTile(
                      icon: Icons.dark_mode_outlined,
                      title: context.tr('menu_theme'),
                      trailing: CupertinoSwitch(
                        value: appState.isDarkMode,
                        onChanged: (_) => appState.toggleTheme(),
                        activeTrackColor: AppColors.red,
                      ),
                      onTap: () => showThemeSheet(context),
                    ),
                    if (appState.isAdmin)
                      _MenuTile(
                        icon: Icons.workspace_premium_outlined,
                        title: context.tr('menu_admin'),
                        onTap: () =>
                            pushPage(context, (_) => const AdminScreen()),
                      ),
                    _MenuTile(
                      icon: Icons.logout_rounded,
                      title: context.tr('menu_logout'),
                      titleColor: AppColors.red,
                      showChevron: false,
                      onTap: () => _logout(context),
                    ),
                  ],
                ),
              ),
            ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _MenuTile extends StatelessWidget {
  const _MenuTile({
    required this.icon,
    required this.title,
    this.trailing,
    this.onTap,
    this.titleColor,
    this.showChevron = true,
  });

  final IconData icon;
  final String title;
  final Widget? trailing;
  final VoidCallback? onTap;
  final Color? titleColor;
  final bool showChevron;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 13),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: context.border, width: 0.6)),
        ),
        child: Row(
          children: [
            Icon(icon, size: 20, color: titleColor ?? context.textColor),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: titleColor ?? context.textColor,
                ),
              ),
            ),
            ?trailing,
            if (showChevron) ...[
              const SizedBox(width: 6),
              Icon(CupertinoIcons.chevron_right, size: 16, color: context.muted),
            ],
          ],
        ),
      ),
    );
  }
}
