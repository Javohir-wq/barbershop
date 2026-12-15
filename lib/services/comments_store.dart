import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data.dart';

class MyComment {
  final String blogId;
  final String blogTitle;
  final String text;
  final String time;

  const MyComment({
    required this.blogId,
    required this.blogTitle,
    required this.text,
    required this.time,
  });

  Map<String, dynamic> toMap() => {
        'blogId': blogId,
        'blogTitle': blogTitle,
        'text': text,
        'time': time,
      };

  factory MyComment.fromMap(Map<String, dynamic> map) => MyComment(
        blogId: map['blogId'] as String? ?? '',
        blogTitle: map['blogTitle'] as String? ?? '',
        text: map['text'] as String? ?? '',
        time: map['time'] as String? ?? '',
      );
}

/// Comments saved to local storage per blog. New comments go at the bottom.
class CommentsStore extends ChangeNotifier {
  static const _kComments = 'comments_by_blog';
  static const _kMine = 'my_comments';

  final Map<String, List<CommentItem>> _byBlog = {};
  final List<MyComment> myComments = [];

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    _byBlog
      ..clear()
      ..addAll(_decode(prefs.getString(_kComments)));
    if (_byBlog.isEmpty) {
      _byBlog.addAll(defaultComments());
    }
    myComments
      ..clear()
      ..addAll(_decodeMine(prefs.getString(_kMine)));
    notifyListeners();
  }

  List<CommentItem> commentsFor(String blogId) {
    return _byBlog.putIfAbsent(blogId, () => []);
  }

  Future<void> addComment({
    required String blogId,
    required String blogTitle,
    required String author,
    required String text,
    required String timeLabel,
  }) async {
    _byBlog.putIfAbsent(blogId, () => []).add(
          CommentItem(author, text, timeLabel),
        );
    myComments.add(
      MyComment(
        blogId: blogId,
        blogTitle: blogTitle,
        text: text,
        time: timeLabel,
      ),
    );
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _kComments,
      jsonEncode(
        _byBlog.map(
          (key, value) => MapEntry(key, value.map((e) => e.toMap()).toList()),
        ),
      ),
    );
    await prefs.setString(
      _kMine,
      jsonEncode(myComments.map((e) => e.toMap()).toList()),
    );
  }

  Map<String, List<CommentItem>> _decode(String? raw) {
    if (raw == null || raw.isEmpty) return {};
    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      return map.map(
        (key, value) => MapEntry(
          key,
          (value as List)
              .map((e) => CommentItem.fromMap(Map<String, dynamic>.from(e as Map)))
              .toList(),
        ),
      );
    } catch (_) {
      return {};
    }
  }

  List<MyComment> _decodeMine(String? raw) {
    if (raw == null || raw.isEmpty) return [];
    try {
      return (jsonDecode(raw) as List)
          .map((e) => MyComment.fromMap(Map<String, dynamic>.from(e as Map)))
          .toList();
    } catch (_) {
      return [];
    }
  }
}

final CommentsStore commentsStore = CommentsStore();
