import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../app_state.dart';

/// Local accounts stored in shared_preferences.
class AuthService {
  static const _kUsers = 'users';

  static const adminEmail = 'admin@barbershop.uz';
  static const adminPassword = 'admin123';

  Future<Map<String, Map<String, dynamic>>> _readUsers() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_kUsers);
    final admin = {
      'name': 'Admin',
      'password': adminPassword,
      'admin': true,
    };
    if (raw == null || raw.isEmpty) {
      return {adminEmail: admin};
    }
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      final users = decoded.map(
        (key, value) =>
            MapEntry(key, Map<String, dynamic>.from(value as Map)),
      );
      users.putIfAbsent(adminEmail, () => admin);
      return users;
    } catch (_) {
      return {adminEmail: admin};
    }
  }

  Future<void> _writeUsers(Map<String, Map<String, dynamic>> users) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kUsers, jsonEncode(users));
  }

  static bool isValidEmail(String email) {
    return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email);
  }

  /// 0 = Oson (weak), 1 = O'rta (medium), 2 = Qiyin (strong).
  static int passwordStrength(String password) {
    var score = 0;
    if (password.length >= 6) score++;
    if (password.length >= 10) score++;
    if (RegExp(r'[A-Z]').hasMatch(password) &&
        RegExp(r'[a-z]').hasMatch(password)) {
      score++;
    }
    if (RegExp(r'[0-9]').hasMatch(password)) score++;
    if (RegExp(r'[^A-Za-z0-9]').hasMatch(password)) score++;
    if (password.length < 6) return 0;
    if (score <= 2) return 0;
    if (score <= 3) return 1;
    return 2;
  }

  /// Returns null on success, or a translation key on error.
  Future<String?> signIn(String email, String password) async {
    final key = email.trim().toLowerCase();
    final users = await _readUsers();
    final user = users[key];
    if (user == null || user['password'] != password) {
      return 'err_invalid';
    }
    appState.signInUser(
      name: user['name'] as String? ?? '',
      email: key,
      admin: user['admin'] == true,
    );
    return null;
  }

  /// Returns null on success, or a translation key on error.
  Future<String?> signUp(String name, String email, String password) async {
    final key = email.trim().toLowerCase();
    final users = await _readUsers();
    if (users.containsKey(key)) {
      return 'err_exists';
    }
    users[key] = {
      'name': name.trim(),
      'password': password,
      'admin': false,
    };
    await _writeUsers(users);
    appState.signInUser(name: name.trim(), email: key);
    return null;
  }
}
