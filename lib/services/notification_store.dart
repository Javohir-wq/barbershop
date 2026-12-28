import 'dart:convert';

// ignore: implementation_imports
import 'package:easy_localization/src/localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'notification_service.dart';

/// In-app notification record. Text is stored as localization keys so the
/// list follows the selected language.
class AppNotification {
  const AppNotification({
    required this.id,
    required this.titleKey,
    required this.bodyKey,
    this.args = const {},
    required this.createdAt,
    this.read = false,
  });

  final String id;
  final String titleKey;
  final String bodyKey;
  final Map<String, String> args;
  final DateTime createdAt;
  final bool read;

  AppNotification copyWith({bool? read}) => AppNotification(
        id: id,
        titleKey: titleKey,
        bodyKey: bodyKey,
        args: args,
        createdAt: createdAt,
        read: read ?? this.read,
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'titleKey': titleKey,
        'bodyKey': bodyKey,
        'args': args,
        'createdAt': createdAt.toIso8601String(),
        'read': read,
      };

  factory AppNotification.fromMap(Map<String, dynamic> map) => AppNotification(
        id: map['id'] as String? ?? '',
        titleKey: map['titleKey'] as String? ?? '',
        bodyKey: map['bodyKey'] as String? ?? '',
        args: (map['args'] as Map?)
                ?.map((k, v) => MapEntry(k.toString(), v.toString())) ??
            const {},
        createdAt:
            DateTime.tryParse(map['createdAt'] as String? ?? '') ??
                DateTime.now(),
        read: map['read'] as bool? ?? false,
      );
}

class NotificationStore extends ChangeNotifier {
  static const _kNotifications = 'app_notifications';

  final List<AppNotification> items = [];
  int _counter = 0;

  int get unreadCount => items.where((e) => !e.read).length;

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_kNotifications);
    items.clear();
    if (raw != null && raw.isNotEmpty) {
      try {
        items.addAll(
          (jsonDecode(raw) as List).map(
            (e) => AppNotification.fromMap(Map<String, dynamic>.from(e as Map)),
          ),
        );
      } catch (_) {
        // Ignore broken cache.
      }
    }
    notifyListeners();
  }

  /// Adds an in-app notification and shows a system notification.
  Future<void> add({
    required String titleKey,
    required String bodyKey,
    Map<String, String> args = const {},
  }) async {
    final now = DateTime.now();
    items.insert(
      0,
      AppNotification(
        id: '${now.microsecondsSinceEpoch}_${_counter++}',
        titleKey: titleKey,
        bodyKey: bodyKey,
        args: args,
        createdAt: now,
      ),
    );
    if (items.length > 50) items.removeRange(50, items.length);
    notifyListeners();
    await _save();
    try {
      final title = Localization.instance.tr(titleKey, namedArgs: args);
      final body = Localization.instance.tr(bodyKey, namedArgs: args);
      await notificationService.show(title: title, body: body);
    } catch (e) {
      debugPrint('Notification show failed: $e');
    }
  }

  Future<void> markAllRead() async {
    if (unreadCount == 0) return;
    for (var i = 0; i < items.length; i++) {
      items[i] = items[i].copyWith(read: true);
    }
    notifyListeners();
    await _save();
  }

  Future<void> clear() async {
    if (items.isEmpty) return;
    items.clear();
    notifyListeners();
    await _save();
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _kNotifications,
      jsonEncode(items.map((e) => e.toMap()).toList()),
    );
  }
}

final NotificationStore notificationStore = NotificationStore();
