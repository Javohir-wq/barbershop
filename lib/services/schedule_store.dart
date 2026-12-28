import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Admin-managed barber free time slots (e.g. "09:00").
class ScheduleStore extends ChangeNotifier {
  static const _kSlots = 'barber_slots';

  final List<String> slots = [];

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_kSlots);
    slots.clear();
    if (raw != null && raw.isNotEmpty) {
      try {
        slots.addAll((jsonDecode(raw) as List).map((e) => e.toString()));
      } catch (_) {
        slots.addAll(_defaultSlots());
      }
    } else {
      slots.addAll(_defaultSlots());
      await _save(prefs);
    }
    _sort();
    notifyListeners();
  }

  List<String> _defaultSlots() => const [
        '09:00',
        '10:00',
        '11:00',
        '12:00',
        '13:00',
        '14:00',
        '15:00',
        '16:00',
        '17:00',
        '18:00',
      ];

  Future<void> _save(SharedPreferences prefs) async {
    await prefs.setString(_kSlots, jsonEncode(slots));
  }

  void _sort() {
    slots.sort();
  }

  Future<void> addSlot(String slot) async {
    final v = slot.trim();
    if (v.isEmpty || slots.contains(v)) return;
    slots.add(v);
    _sort();
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await _save(prefs);
  }

  Future<void> removeSlot(String slot) async {
    slots.remove(slot);
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await _save(prefs);
  }
}

final ScheduleStore scheduleStore = ScheduleStore();