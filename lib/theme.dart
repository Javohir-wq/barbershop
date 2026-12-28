import 'package:cupertino_ui/cupertino_ui.dart'
    show CupertinoPageTransitionsBuilder;
import 'package:material_ui/material_ui.dart';

/// iPhone-style palette: system black/grey surfaces with crimson and gold accents.
class AppColors {
  static const red = Color(0xFFE5383B);
  static const redDeep = Color(0xFFB2171B);
  static const gold = Color(0xFFE0B15C);
  static const goldDeep = Color(0xFFB8863A);
  static const cream = Color(0xFFF5ECD9);
  static const black = Color(0xFF000000);
  static const darkCard = Color(0xFF1C1C1E);
  static const darkCard2 = Color(0xFF2C2C2E);
  static const darkBorder = Color(0xFF38383A);
  static const grey = Color(0xFF8E8E93);
  static const lightBg = Color(0xFFF2F2F7);
  static const lightCard = Color(0xFFFFFFFF);
  static const lightCard2 = Color(0xFFE5E5EA);
  static const lightBorder = Color(0xFFD1D1D6);
  static const lightText = Color(0xFF000000);
  static const lightMuted = Color(0xFF8E8E93);
}

ThemeData buildAppTheme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  final scheme = ColorScheme.fromSeed(
    seedColor: AppColors.red,
    brightness: brightness,
  ).copyWith(
    primary: AppColors.red,
    onPrimary: Colors.white,
    secondary: AppColors.gold,
    onSecondary: AppColors.black,
    surface: dark ? AppColors.darkCard : AppColors.lightCard,
    onSurface: dark ? Colors.white : AppColors.lightText,
  );
  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    platform: TargetPlatform.iOS,
    colorScheme: scheme,
    scaffoldBackgroundColor: Colors.transparent,
    splashFactory: NoSplash.splashFactory,
    splashColor: Colors.transparent,
    highlightColor: Colors.transparent,
    hoverColor: Colors.transparent,
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.android: CupertinoPageTransitionsBuilder(),
        TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
        TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
        TargetPlatform.windows: CupertinoPageTransitionsBuilder(),
        TargetPlatform.linux: CupertinoPageTransitionsBuilder(),
        TargetPlatform.fuchsia: CupertinoPageTransitionsBuilder(),
      },
    ),
    appBarTheme: const AppBarTheme(backgroundColor: Colors.transparent),
    dividerTheme: DividerThemeData(
      color: dark ? AppColors.darkBorder : AppColors.lightBorder,
      thickness: 0.5,
      space: 1,
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: dark ? AppColors.darkCard2 : AppColors.lightCard,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: dark ? AppColors.darkCard : AppColors.lightCard,
      surfaceTintColor: Colors.transparent,
      modalBackgroundColor:
          dark ? AppColors.darkCard : AppColors.lightCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: dark ? AppColors.darkCard2 : AppColors.lightText,
      contentTextStyle: const TextStyle(
        color: Colors.white,
        fontWeight: FontWeight.w600,
        fontSize: 13,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
    textSelectionTheme: const TextSelectionThemeData(
      cursorColor: AppColors.red,
      selectionColor: Color(0x55E5383B),
    ),
  );
}

extension AppThemeX on BuildContext {
  bool get isDark => Theme.of(this).brightness == Brightness.dark;
  Color get bg => isDark ? AppColors.black : AppColors.lightBg;
  /// Frosted iOS card that lets the photo background show through.
  Color get card => isDark
      ? AppColors.darkCard.withValues(alpha: 0.82)
      : Colors.white.withValues(alpha: 0.86);
  Color get card2 => isDark
      ? AppColors.darkCard2.withValues(alpha: 0.88)
      : AppColors.lightCard2.withValues(alpha: 0.88);
  Color get textColor => isDark ? Colors.white : AppColors.lightText;
  Color get muted => isDark ? AppColors.grey : AppColors.lightMuted;
  Color get border => isDark ? AppColors.darkBorder : AppColors.lightBorder;
  Color get gold => isDark ? AppColors.gold : AppColors.goldDeep;
  Color get softRed => isDark
      ? AppColors.red.withValues(alpha: 0.18)
      : AppColors.red.withValues(alpha: 0.10);
  Color get softGold => isDark
      ? AppColors.gold.withValues(alpha: 0.16)
      : AppColors.goldDeep.withValues(alpha: 0.12);
  /// Translucent bar fill used by the iOS tab bar.
  Color get barFill => isDark
      ? AppColors.darkCard.withValues(alpha: 0.82)
      : Colors.white.withValues(alpha: 0.82);
}
