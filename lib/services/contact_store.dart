import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data.dart';

class ContactStore extends ChangeNotifier {
  static const _kContact = 'contact_info';

  ContactInfo info = ContactInfo.fromMap(defaultContactInfo.toMap());

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_kContact);
    if (raw != null && raw.isNotEmpty) {
      try {
        info = ContactInfo.fromMap(
          Map<String, dynamic>.from(jsonDecode(raw) as Map),
        );
      } catch (_) {
        info = ContactInfo.fromMap(defaultContactInfo.toMap());
      }
    } else {
      info = ContactInfo.fromMap(defaultContactInfo.toMap());
      await _save(prefs);
    }
    notifyListeners();
  }

  Future<void> save(ContactInfo value) async {
    info = value;
    final prefs = await SharedPreferences.getInstance();
    await _save(prefs);
    notifyListeners();
  }

  Future<void> _save(SharedPreferences prefs) async {
    await prefs.setString(_kContact, jsonEncode(info.toMap()));
  }
}

final ContactStore contactStore = ContactStore();
