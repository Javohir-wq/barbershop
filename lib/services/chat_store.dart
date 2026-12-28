import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'content_repo.dart';

class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.from,
    required this.text,
    required this.createdAt,
  });

  final String id;
  final String from;
  final String text;
  final DateTime createdAt;

  Map<String, dynamic> toMap() => {
        'id': id,
        'from': from,
        'text': text,
        'createdAt': createdAt.toIso8601String(),
      };

  factory ChatMessage.fromMap(Map<String, dynamic> map) => ChatMessage(
        id: map['id'] as String? ?? '',
        from: map['from'] as String? ?? '',
        text: map['text'] as String? ?? '',
        createdAt: DateTime.tryParse(map['createdAt'] as String? ?? '') ??
            DateTime.now(),
      );
}

/// Two-person chat. Messages are saved on the device and stay there until the
/// user deletes them. With Firebase configured they also sync through
/// Firestore, so both phones see the same conversation.
class ChatStore extends ChangeNotifier {
  static const _kMessages = 'chat_messages';

  final Map<String, List<ChatMessage>> _chats = {};

  static String chatId(String a, String b) {
    final x = a.trim().toLowerCase();
    final y = b.trim().toLowerCase();
    return x.compareTo(y) <= 0 ? '${x}__$y' : '${y}__$x';
  }

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_kMessages);
    _chats.clear();
    if (raw != null && raw.isNotEmpty) {
      try {
        final decoded = jsonDecode(raw) as Map<String, dynamic>;
        decoded.forEach((key, value) {
          _chats[key] = (value as List)
              .map(
                (e) =>
                    ChatMessage.fromMap(Map<String, dynamic>.from(e as Map)),
              )
              .toList();
        });
      } catch (_) {
        // Ignore broken cache.
      }
    }
    notifyListeners();
  }

  List<ChatMessage> messagesFor(String me, String peer) {
    final list = _chats[chatId(me, peer)];
    if (list == null) return const [];
    final sorted = List<ChatMessage>.of(list)
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
    return List.unmodifiable(sorted);
  }

  ChatMessage? lastMessage(String me, String peer) {
    final list = messagesFor(me, peer);
    return list.isEmpty ? null : list.last;
  }

  Future<void> send({
    required String me,
    required String peer,
    required String text,
  }) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;
    final now = DateTime.now();
    final message = ChatMessage(
      id: '${now.microsecondsSinceEpoch}',
      from: me.trim().toLowerCase(),
      text: trimmed,
      createdAt: now,
    );
    final id = chatId(me, peer);
    final list = _chats.putIfAbsent(id, () => []);
    list.add(message);
    notifyListeners();
    await _save();
    await _pushToFirestore(id, message);
  }

  Future<void> deleteMessage(
    String me,
    String peer,
    String messageId,
  ) async {
    final id = chatId(me, peer);
    _chats[id]?.removeWhere((m) => m.id == messageId);
    notifyListeners();
    await _save();
    if (!ContentRepo.firebaseReady) return;
    try {
      await FirebaseFirestore.instance
          .collection('chats')
          .doc(id)
          .collection('messages')
          .doc(messageId)
          .delete()
          .timeout(const Duration(seconds: 4));
    } catch (e) {
      debugPrint('Chat delete message failed: $e');
    }
  }

  Future<void> deleteChat(String me, String peer) async {
    final id = chatId(me, peer);
    _chats.remove(id);
    notifyListeners();
    await _save();
    if (!ContentRepo.firebaseReady) return;
    try {
      final snap = await FirebaseFirestore.instance
          .collection('chats')
          .doc(id)
          .collection('messages')
          .get()
          .timeout(const Duration(seconds: 4));
      for (final doc in snap.docs) {
        await doc.reference.delete();
      }
    } catch (e) {
      debugPrint('Chat delete failed: $e');
    }
  }

  /// Loads newer messages from Firestore when it is configured.
  Future<void> syncFromFirestore(String me, String peer) async {
    if (!ContentRepo.firebaseReady) return;
    final id = chatId(me, peer);
    try {
      final snap = await FirebaseFirestore.instance
          .collection('chats')
          .doc(id)
          .collection('messages')
          .get()
          .timeout(const Duration(seconds: 4));
      final list = _chats.putIfAbsent(id, () => []);
      final existing = list.map((m) => m.id).toSet();
      var changed = false;
      for (final doc in snap.docs) {
        final message = ChatMessage.fromMap(doc.data());
        if (message.id.isEmpty || existing.contains(message.id)) continue;
        list.add(message);
        changed = true;
      }
      if (changed) {
        notifyListeners();
        await _save();
      }
    } catch (e) {
      debugPrint('Chat sync failed: $e');
    }
  }

  Future<void> _pushToFirestore(String chatId, ChatMessage message) async {
    if (!ContentRepo.firebaseReady) return;
    try {
      await FirebaseFirestore.instance
          .collection('chats')
          .doc(chatId)
          .collection('messages')
          .doc(message.id)
          .set(message.toMap())
          .timeout(const Duration(seconds: 4));
    } catch (e) {
      debugPrint('Chat send failed: $e');
    }
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _kMessages,
      jsonEncode(
        _chats.map(
          (key, value) =>
              MapEntry(key, value.map((m) => m.toMap()).toList()),
        ),
      ),
    );
  }
}

final ChatStore chatStore = ChatStore();
