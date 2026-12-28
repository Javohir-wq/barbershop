import 'package:cupertino_ui/cupertino_ui.dart'
    show CupertinoIcons, CupertinoSwitch;
import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../data.dart';
import '../data/shops.dart';
import '../services/navigation.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'about_screen.dart';
import 'sheets.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  void _showCitySheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(sheetContext).size.height * 0.75,
          ),
          decoration: BoxDecoration(
            color: sheetContext.card,
            borderRadius:
                const BorderRadius.vertical(top: Radius.circular(28)),
          ),
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          child: ListenableBuilder(
            listenable: appState,
            builder: (context, _) {
              final lang = appState.localeCode;
              return Column(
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
                    context.tr('settings_choose_city'),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: context.textColor,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Flexible(
                    child: ListView.separated(
                      shrinkWrap: true,
                      itemCount: cities.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 6),
                      itemBuilder: (context, i) {
                        final c = cities[i];
                        final selected = c.id == appState.selectedCityId;
                        return GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () {
                            appState.setSelectedCity(c.id);
                            Navigator.pop(sheetContext);
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 12),
                            decoration: BoxDecoration(
                              color: selected
                                  ? AppColors.red.withValues(alpha: 0.12)
                                  : context.card2,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: selected
                                    ? AppColors.red
                                    : Colors.transparent,
                              ),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.location_on_rounded,
                                    color: AppColors.red, size: 18),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    c.name(lang),
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: context.textColor,
                                    ),
                                  ),
                                ),
                                if (selected)
                                  const Icon(
                                      CupertinoIcons.check_mark_circled_solid,
                                      color: AppColors.red,
                                      size: 20),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              );
            },
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            ScreenHeader(
              title: context.tr('settings_title'),
              onBack: () => Navigator.of(context).pop(),
            ),
            Expanded(
              child: ListenableBuilder(
                listenable: appState,
                builder: (context, _) {
                  final currentLang = languages
                          .where((l) => l.code == appState.localeCode)
                          .firstOrNull ??
                      languages.first;
                  final city = cityById(appState.selectedCityId);
                  return ListView(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                    children: [
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: context.softGold,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: AppColors.gold.withValues(alpha: 0.35),
                          ),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.cloud_off_rounded,
                                color: AppColors.gold, size: 22),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    context.tr('settings_offline_title'),
                                    style: TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w800,
                                      color: context.textColor,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    context.tr('settings_offline_text'),
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      color: context.muted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),
                      Text(
                        context.tr('settings_section_general'),
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: context.muted,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        decoration: BoxDecoration(
                          color: context.card,
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(color: context.border),
                        ),
                        child: Column(
                          children: [
                            _SettingsTile(
                              icon: Icons.language_rounded,
                              title: context.tr('menu_language'),
                              subtitle: context.tr('settings_language_sub'),
                              value: currentLang.label,
                              onTap: () => showLanguageSheet(context),
                            ),
                            _SettingsTile(
                              icon: Icons.dark_mode_outlined,
                              title: context.tr('menu_theme'),
                              subtitle: context.tr('settings_theme_sub'),
                              trailing: CupertinoSwitch(
                                value: appState.isDarkMode,
                                onChanged: (_) => appState.toggleTheme(),
                                activeTrackColor: AppColors.red,
                              ),
                              onTap: () => showThemeSheet(context),
                            ),
                            _SettingsTile(
                              icon: Icons.location_on_outlined,
                              title: context.tr('map_your_city'),
                              subtitle: context.tr('settings_city_sub'),
                              value: city.name(appState.localeCode),
                              onTap: () => _showCitySheet(context),
                            ),
                            _SettingsTile(
                              icon: Icons.info_outline_rounded,
                              title: context.tr('settings_about'),
                              value: context.tr('settings_version'),
                              showDivider: false,
                              onTap: () =>
                                  pushPage(context, (_) => const AboutScreen()),
                            ),
                          ],
                        ),
                      ),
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
}

class _SettingsTile extends StatelessWidget {
  const _SettingsTile({
    required this.icon,
    required this.title,
    this.subtitle,
    this.value,
    this.trailing,
    this.onTap,
    this.showDivider = true,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final String? value;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 13),
        decoration: BoxDecoration(
          border: showDivider
              ? Border(bottom: BorderSide(color: context.border, width: 0.6))
              : null,
        ),
        child: Row(
          children: [
            Icon(icon, size: 20, color: AppColors.gold),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: context.textColor,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle!,
                      style: TextStyle(fontSize: 11.5, color: context.muted),
                    ),
                  ],
                ],
              ),
            ),
            ?trailing,
            if (value != null) ...[
              const SizedBox(width: 8),
              Text(
                value!,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: context.muted,
                ),
              ),
            ],
            if (trailing == null) ...[
              const SizedBox(width: 6),
              Icon(CupertinoIcons.chevron_right, size: 16, color: context.muted),
            ],
          ],
        ),
      ),
    );
  }
}
