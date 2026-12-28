import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// App-wide state saved to local storage (theme, language, user session).
class AppState extends ChangeNotifier {
  static const _kTheme = 'theme_dark';
  static const _kLocale = 'locale_code';
  static const _kLoggedIn = 'logged_in';
  static const _kName = 'user_name';
  static const _kEmail = 'user_email';
  static const _kPhone = 'user_phone';
  static const _kAdmin = 'is_admin';
  static const _kIntro = 'intro_seen';
  static const _kProfileImage = 'profile_image';
  static const _kCity = 'selected_city';

  ThemeMode themeMode = ThemeMode.dark;
  String localeCode = 'uz';
  bool loggedIn = false;
  String userName = '';
  String userEmail = '';
  String userPhone = '';
  bool isAdmin = false;
  bool introSeen = false;
  String profileImage = '';
  String selectedCityId = 'tashkent';

  SharedPreferences? _prefs;

  bool get isDarkMode => themeMode == ThemeMode.dark;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    _prefs = prefs;
    themeMode = (prefs.getBool(_kTheme) ?? true) ? ThemeMode.dark : ThemeMode.light;
    final savedLocale = prefs.getString(_kLocale);
    localeCode = const ['uz', 'ru', 'en'].contains(savedLocale)
        ? savedLocale!
        : 'uz';
    loggedIn = prefs.getBool(_kLoggedIn) ?? false;
    userName = prefs.getString(_kName) ?? '';
    userEmail = prefs.getString(_kEmail) ?? '';
    userPhone = prefs.getString(_kPhone) ?? '';
    isAdmin = prefs.getBool(_kAdmin) ?? false;
    introSeen = prefs.getBool(_kIntro) ?? false;
    profileImage = prefs.getString(_kProfileImage) ?? '';
    selectedCityId = prefs.getString(_kCity) ?? 'tashkent';
  }

  void setSelectedCity(String id) {
    selectedCityId = id;
    _prefs?.setString(_kCity, id);
    notifyListeners();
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

  Future<void> signInUser({
    required String name,
    required String email,
    String phone = '',
    bool admin = false,
  }) async {
    loggedIn = true;
    userName = name;
    userEmail = email;
    userPhone = phone;
    isAdmin = admin;
    notifyListeners();
    final prefs = _prefs ?? await SharedPreferences.getInstance();
    _prefs = prefs;
    await prefs.setBool(_kLoggedIn, true);
    await prefs.setString(_kName, name);
    await prefs.setString(_kEmail, email);
    await prefs.setString(_kPhone, phone);
    await prefs.setBool(_kAdmin, admin);
  }

  void setUserName(String name) {
    userName = name;
    _prefs?.setString(_kName, name);
    notifyListeners();
  }

  /// Keeps the user logged in, but removes admin rights.
  void clearAdminRights() {
    if (!isAdmin) return;
    isAdmin = false;
    _prefs?.setBool(_kAdmin, false);
    notifyListeners();
  }

  void signOut() {
    loggedIn = false;
    userName = '';
    userEmail = '';
    userPhone = '';
    isAdmin = false;
    profileImage = '';
    _prefs?.setBool(_kLoggedIn, false);
    _prefs?.remove(_kName);
    _prefs?.remove(_kEmail);
    _prefs?.remove(_kPhone);
    _prefs?.setBool(_kAdmin, false);
    _prefs?.remove(_kProfileImage);
    notifyListeners();
  }

  void setProfileImage(String path) {
    profileImage = path;
    if (path.isEmpty) {
      _prefs?.remove(_kProfileImage);
    } else {
      _prefs?.setString(_kProfileImage, path);
    }
    notifyListeners();
  }
}

final AppState appState = AppState();
