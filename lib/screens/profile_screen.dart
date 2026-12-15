import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../data.dart';
import '../services/navigation.dart';
import '../theme.dart';
import 'admin_screen.dart';
import 'login_screen.dart';
import 'my_bookings_screen.dart';
import 'my_comments_screen.dart';
import 'sheets.dart';
import 'simple_page.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  void _open(
    BuildContext context, {
    required String title,
    required IconData icon,
    required String message,
  }) {
    pushPage(
      context,
      (_) => SimplePage(title: title, icon: icon, message: message),
    );
  }

  void _logout(BuildContext context) {
    appState.signOut();
    pushPage(context, (_) => const LoginScreen(), clear: true);
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: ListenableBuilder(
        listenable: appState,
        builder: (context, _) {
          final name = appState.userName.isEmpty ? 'Admin' : appState.userName;
          final role =
              appState.isAdmin ? context.tr('profile_admin') : context.tr('profile_user');
          final currentLang = languages
                  .where((l) => l.code == appState.localeCode)
                  .firstOrNull ??
              languages.first;

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 24, 16, 24),
            children: [
              Center(
                child: Container(
                  width: 88,
                  height: 88,
                  decoration: BoxDecoration(
                    color: context.card2,
                    shape: BoxShape.circle,
                    border: Border.all(color: context.border),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    name.isNotEmpty ? name[0].toUpperCase() : '?',
                    style: TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.w900,
                      color: context.textColor,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                name,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: context.textColor,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                role,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: context.muted),
              ),
              const SizedBox(height: 24),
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
                      icon: Icons.settings_outlined,
                      title: context.tr('menu_settings'),
                      onTap: () => _open(
                        context,
                        title: context.tr('menu_settings'),
                        icon: Icons.settings_outlined,
                        message: context.tr('settings_soon'),
                      ),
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
                      trailing: Switch(
                        value: appState.isDarkMode,
                        onChanged: (_) => appState.toggleTheme(),
                        activeThumbColor: Colors.white,
                        activeTrackColor: AppColors.red,
                        inactiveThumbColor: Colors.white,
                        inactiveTrackColor: context.border,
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
              Icon(Icons.chevron_right_rounded, size: 20, color: context.muted),
            ],
          ],
        ),
      ),
    );
  }
}
