import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:crypto/crypto.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../app_state.dart';
import 'content_repo.dart';

/// Registered user shown in the chat list.
class ChatUser {
  const ChatUser({required this.name, required this.email, this.phone = ''});

  final String name;
  final String email;
  final String phone;
}

/// Accounts stored on the device. Passwords are stored as SHA-256 hashes.
/// When Firebase is configured, profiles are also written to Firestore so
/// different phones can find each other in the chat.
class AuthService {
  static const _kUsers = 'users';

  static const adminEmail = 'abdusalomov.j780@gmail.com';
  static const adminPassword = 'admin123';

  static String _hash(String value) =>
      sha256.convert(utf8.encode(value)).toString();

  /// Converts an Uzbek number to `+998XXXXXXXXX`. Returns null when invalid.
  static String? normalizePhone(String phone) {
    final digits = phone.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.length == 9) return '+998$digits';
    if (digits.length == 12 && digits.startsWith('998')) return '+$digits';
    return null;
  }

  Future<Map<String, Map<String, dynamic>>> _readUsers() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_kUsers);
    final admin = {
      'name': 'Admin',
      'phone': '',
      'passwordHash': _hash(adminPassword),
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
      // Remove the old admin account and any non-allowed admin accounts.
      users.remove('admin@barbershop.uz');
      users.removeWhere(
        (key, value) => value['admin'] == true && key != adminEmail,
      );
      for (final entry in users.entries) {
        final value = entry.value;
        // Move old plain passwords to hashes.
        final oldPassword = value.remove('password');
        if (value['passwordHash'] == null && oldPassword is String) {
          value['passwordHash'] = _hash(oldPassword);
        }
        if (entry.key != adminEmail) {
          value['admin'] = false;
        }
      }
      users[adminEmail] = admin;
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

  static bool isValidPhone(String phone) => normalizePhone(phone) != null;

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

  /// Logs in with a registered email or phone number and password.
  /// Returns null on success, or a translation key on error.
  Future<String?> signIn(String login, String password) async {
    final input = login.trim().toLowerCase();
    final users = await _readUsers();
    String? key;
    if (input.contains('@')) {
      if (!isValidEmail(input)) return 'err_email_invalid';
      key = input;
    } else {
      final phone = normalizePhone(input);
      if (phone == null) return 'err_phone_invalid';
      for (final entry in users.entries) {
        if (entry.value['phone'] == phone) {
          key = entry.key;
          break;
        }
      }
      if (key == null) return 'err_invalid';
    }
    final user = users[key];
    if (user == null || user['passwordHash'] != _hash(password)) {
      return 'err_invalid';
    }
    final isAdmin = key == adminEmail && user['admin'] == true;
    await appState.signInUser(
      name: user['name'] as String? ?? '',
      email: key,
      phone: user['phone'] as String? ?? '',
      admin: isAdmin,
    );
    return null;
  }

  /// Creates a real account: name, email, phone (+) and password.
  /// Returns null on success, or a translation key on error.
  Future<String?> signUp(
    String name,
    String email,
    String password, {
    String phone = '',
  }) async {
    final key = email.trim().toLowerCase();
    if (name.trim().isEmpty) return 'err_fields';
    if (!isValidEmail(key)) return 'err_email_invalid';
    final normalizedPhone = normalizePhone(phone);
    if (normalizedPhone == null) return 'err_phone_invalid';
    final users = await _readUsers();
    if (users.containsKey(key)) {
      return 'err_exists';
    }
    for (final entry in users.entries) {
      if (entry.key != key && entry.value['phone'] == normalizedPhone) {
        return 'err_phone_taken';
      }
    }
    users[key] = {
      'name': name.trim(),
      'phone': normalizedPhone,
      'passwordHash': _hash(password),
      'admin': false,
    };
    await _writeUsers(users);
    await appState.signInUser(
      name: name.trim(),
      email: key,
      phone: normalizedPhone,
      admin: key == adminEmail && password == adminPassword,
    );
    await _syncProfileToFirestore(
      email: key,
      name: name.trim(),
      phone: normalizedPhone,
    );
    return null;
  }

  /// Changes the name of the logged-in user.
  Future<void> updateName(String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    final email = appState.userEmail.toLowerCase();
    final users = await _readUsers();
    final user = users[email];
    if (user != null) {
      user['name'] = trimmed;
      await _writeUsers(users);
    }
    appState.setUserName(trimmed);
    await _syncProfileToFirestore(
      email: email,
      name: trimmed,
      phone: appState.userPhone,
    );
  }

  /// All other registered accounts. Used by the chat list.
  Future<List<ChatUser>> chatUsers() async {
    final me = appState.userEmail.toLowerCase();
    final users = await _readUsers();
    final result = <String, ChatUser>{};
    for (final entry in users.entries) {
      if (entry.key == me) continue;
      result[entry.key] = ChatUser(
        name: entry.value['name'] as String? ?? entry.key,
        email: entry.key,
        phone: entry.value['phone'] as String? ?? '',
      );
    }
    if (ContentRepo.firebaseReady) {
      try {
        final snap = await FirebaseFirestore.instance
            .collection('users')
            .get()
            .timeout(const Duration(seconds: 4));
        for (final doc in snap.docs) {
          final email = doc.id.toLowerCase();
          if (email == me) continue;
          final data = doc.data();
          final name = data['name'] as String? ?? '';
          if (name.isEmpty) continue;
          result.putIfAbsent(
            email,
            () => ChatUser(
              name: name,
              email: email,
              phone: data['phone'] as String? ?? '',
            ),
          );
        }
      } catch (e) {
        debugPrint('Chat users load failed: $e');
      }
    }
    final list = result.values.toList()
      ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    return list;
  }

  Future<void> _syncProfileToFirestore({
    required String email,
    required String name,
    required String phone,
  }) async {
    if (!ContentRepo.firebaseReady || email.isEmpty) return;
    try {
      await FirebaseFirestore.instance.collection('users').doc(email).set({
        'name': name,
        'phone': phone,
      }).timeout(const Duration(seconds: 4));
    } catch (e) {
      debugPrint('Profile sync failed: $e');
    }
  }
}
