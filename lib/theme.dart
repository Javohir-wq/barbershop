import 'package:material_ui/material_ui.dart';

class AppColors {
  static const red = Color(0xFFE51F2B);
  static const redDeep = Color(0xFFA80F19);
  static const black = Color(0xFF0A0A0A);
  static const darkCard = Color(0xFF161616);
  static const darkCard2 = Color(0xFF1F1F1F);
  static const darkBorder = Color(0xFF2B2B2B);
  static const grey = Color(0xFF9E9E9E);
  static const lightBg = Color(0xFFF4F4F4);
  static const lightCard = Color(0xFFFFFFFF);
  static const lightBorder = Color(0xFFE3E3E3);
}

ThemeData buildAppTheme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  final scheme = ColorScheme.fromSeed(
    seedColor: AppColors.red,
    brightness: brightness,
  ).copyWith(
    primary: AppColors.red,
    onPrimary: Colors.white,
    surface: dark ? AppColors.darkCard : AppColors.lightCard,
  );
  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
    scaffoldBackgroundColor: dark ? AppColors.black : AppColors.lightBg,
    fontFamily: 'Roboto',
    appBarTheme: const AppBarTheme(backgroundColor: Colors.transparent),
    splashColor: AppColors.red.withValues(alpha: 0.12),
    highlightColor: Colors.transparent,
  );
}

extension AppThemeX on BuildContext {
  bool get isDark => Theme.of(this).brightness == Brightness.dark;
  Color get bg => isDark ? AppColors.black : AppColors.lightBg;
  Color get card => isDark ? AppColors.darkCard : AppColors.lightCard;
  Color get card2 => isDark ? AppColors.darkCard2 : const Color(0xFFECECEC);
  Color get textColor => isDark ? Colors.white : const Color(0xFF111111);
  Color get muted => isDark ? AppColors.grey : const Color(0xFF6B6B6B);
  Color get border => isDark ? AppColors.darkBorder : AppColors.lightBorder;
}
