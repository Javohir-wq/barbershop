import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// App-wide state saved to local storage (theme, language, user session).
class AppState extends ChangeNotifier {
  static const _kTheme = 'theme_dark';
  static const _kLocale = 'locale_code';
  static const _kLoggedIn = 'logged_in';
  static const _kName = 'user_name';
  static const _kEmail = 'user_email';
  static const _kAdmin = 'is_admin';
  static const _kIntro = 'intro_seen';

  ThemeMode themeMode = ThemeMode.dark;
  String localeCode = 'uz';
  bool loggedIn = false;
  String userName = '';
  String userEmail = '';
  bool isAdmin = false;
  bool introSeen = false;

  SharedPreferences? _prefs;

  bool get isDarkMode => themeMode == ThemeMode.dark;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    _prefs = prefs;
    themeMode = (prefs.getBool(_kTheme) ?? true) ? ThemeMode.dark : ThemeMode.light;
    localeCode = prefs.getString(_kLocale) ?? 'uz';
    loggedIn = prefs.getBool(_kLoggedIn) ?? false;
    userName = prefs.getString(_kName) ?? '';
    userEmail = prefs.getString(_kEmail) ?? '';
    isAdmin = prefs.getBool(_kAdmin) ?? false;
    introSeen = prefs.getBool(_kIntro) ?? false;
  }

  void setThemeMode(ThemeMode mode) {
    themeMode = mode;
    _prefs?.setBool(_kTheme, mode == ThemeMode.dark);
    notifyListeners();
  }

  void toggleTheme() {
    setThemeMode(isDarkMode ? ThemeMode.light : ThemeMode.dark);
  }

  void setLocaleCode(String code) {
    localeCode = code;
    _prefs?.setString(_kLocale, code);
    notifyListeners();
  }

  void setIntroSeen(bool value) {
    introSeen = value;
    _prefs?.setBool(_kIntro, value);
    notifyListeners();
  }

  void signInUser({
    required String name,
    required String email,
    bool admin = false,
  }) {
    loggedIn = true;
    userName = name;
    userEmail = email;
    isAdmin = admin;
    _prefs?.setBool(_kLoggedIn, true);
    _prefs?.setString(_kName, name);
    _prefs?.setString(_kEmail, email);
    _prefs?.setBool(_kAdmin, admin);
    notifyListeners();
  }

  void signOut() {
    loggedIn = false;
    userName = '';
    userEmail = '';
    isAdmin = false;
    _prefs?.setBool(_kLoggedIn, false);
    _prefs?.remove(_kName);
    _prefs?.remove(_kEmail);
    _prefs?.setBool(_kAdmin, false);
    notifyListeners();
  }
}

final AppState appState = AppState();
