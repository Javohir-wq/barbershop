import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../data.dart';
import '../theme.dart';
import '../widgets/common.dart';

class _SheetShell extends StatelessWidget {
  const _SheetShell({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: context.card,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.fromLTRB(
        20,
        12,
        20,
        22 + MediaQuery.of(context).viewInsets.bottom,
      ),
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
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }
}

class _SelectTile extends StatelessWidget {
  const _SelectTile({
    required this.leading,
    required this.title,
    required this.selected,
    required this.onTap,
  });

  final Widget leading;
  final String title;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: selected
                ? AppColors.red.withValues(alpha: 0.12)
                : context.card2,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selected ? AppColors.red : Colors.transparent,
            ),
          ),
          child: Row(
            children: [
              SizedBox(width: 28, child: Center(child: leading)),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: context.textColor,
                  ),
                ),
              ),
              Icon(
                selected
                    ? CupertinoIcons.check_mark_circled_solid
                    : CupertinoIcons.circle,
                color: selected ? AppColors.red : context.muted,
                size: 22,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

void showLanguageSheet(BuildContext context) {
  var selected = appState.localeCode;
  final messenger = ScaffoldMessenger.of(context);
  showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) {
      return StatefulBuilder(
        builder: (context, setSheetState) {
          return _SheetShell(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  context.tr('lang_sheet_title'),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: context.textColor,
                  ),
                ),
                const SizedBox(height: 16),
                for (final language in languages)
                  _SelectTile(
                    leading: Text(
                      language.flag,
                      style: const TextStyle(fontSize: 22),
                    ),
                    title: language.label,
                    selected: selected == language.code,
                    onTap: () => setSheetState(() => selected = language.code),
                  ),
                const SizedBox(height: 8),
                RedButton(
                  label: context.tr('lang_apply'),
                  onTap: () {
                    final lang = languages.firstWhere((l) => l.code == selected);
                    // MaterialApp.locale follows appState, so this rebuilds
                    // the app with the new language.
                    appState.setLocaleCode(selected);
                    Navigator.pop(sheetContext);
                    messenger.showSnackBar(
                      SnackBar(
                        content: Text(
                          'lang_selected'.tr(
                            namedArgs: {'lang': lang.label},
                          ),
                        ),
                        backgroundColor: AppColors.red,
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  },
                ),
              ],
            ),
          );
        },
      );
    },
  );
}

void showThemeSheet(BuildContext context) {
  var selected = appState.themeMode;
  final messenger = ScaffoldMessenger.of(context);
  showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) {
      return StatefulBuilder(
        builder: (context, setSheetState) {
          return _SheetShell(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  context.tr('theme_sheet_title'),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: context.textColor,
                  ),
                ),
                const SizedBox(height: 16),
                _SelectTile(
                  leading: Icon(Icons.dark_mode_rounded,
                      color: selected == ThemeMode.dark
                          ? AppColors.red
                          : context.muted,
                      size: 21),
                  title: context.tr('theme_dark'),
                  selected: selected == ThemeMode.dark,
                  onTap: () => setSheetState(() => selected = ThemeMode.dark),
                ),
                _SelectTile(
                  leading: Icon(Icons.light_mode_rounded,
                      color: selected == ThemeMode.light
                          ? AppColors.red
                          : context.muted,
                      size: 21),
                  title: context.tr('theme_light'),
                  selected: selected == ThemeMode.light,
                  onTap: () => setSheetState(() => selected = ThemeMode.light),
                ),
                const SizedBox(height: 8),
                RedButton(
                  label: context.tr('theme_apply'),
                  onTap: () {
                    appState.setThemeMode(selected);
                    Navigator.pop(sheetContext);
                    messenger.showSnackBar(
                      SnackBar(
                        content: Text(
                          messenger.context.tr(
                            selected == ThemeMode.dark
                                ? 'theme_dark_on'
                                : 'theme_light_on',
                          ),
                        ),
                        backgroundColor: AppColors.red,
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  },
                ),
              ],
            ),
          );
        },
      );
    },
  );
}
