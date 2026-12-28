import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data.dart';

/// Content (banners, services, blogs) from Firestore when it is configured,
/// otherwise from local storage with default data.
class ContentRepo extends ChangeNotifier {
  static bool firebaseReady = false;

  static const int maxBanners = 3;
  static const _kBanners = 'content_banners';
  static const _kServices = 'content_services';
  static const _kBlogs = 'content_blogs';

  List<BannerItem> banners = List.of(defaultBanners);
  List<ServiceItem> services = List.of(defaultServices);
  List<BlogItem> blogs = List.of(defaultBlogs);

  FirebaseFirestore? get _db =>
      firebaseReady ? FirebaseFirestore.instance : null;

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    banners = _readBanners(prefs) ?? List.of(defaultBanners);
    if (banners.length > maxBanners) {
      banners = banners.take(maxBanners).toList();
    }
    services = _readServices(prefs) ?? List.of(defaultServices);
    blogs = _readBlogs(prefs) ?? List.of(defaultBlogs);

    final db = _db;
    if (db != null) {
      try {
        final b = await db
            .collection('banners')
            .get()
            .timeout(const Duration(seconds: 4));
        if (b.docs.isEmpty) {
          for (final item in defaultBanners) {
            await db.collection('banners').doc(item.id).set(item.toMap());
          }
        } else {
          banners = b.docs
              .map((d) => BannerItem.fromMap(_withId(d.data(), d.id)))
              .take(maxBanners)
              .toList();
        }

        final s = await db
            .collection('services')
            .get()
            .timeout(const Duration(seconds: 4));
        if (s.docs.isEmpty) {
          for (final item in defaultServices) {
            await db.collection('services').doc(item.id).set(item.toMap());
          }
        } else {
          services = s.docs
              .map((d) => ServiceItem.fromMap(_withId(d.data(), d.id)))
              .toList();
        }

        final bl = await db
            .collection('blogs')
            .get()
            .timeout(const Duration(seconds: 4));
        if (bl.docs.isEmpty) {
          for (final item in defaultBlogs) {
            await db.collection('blogs').doc(item.id).set(item.toMap());
          }
        } else {
          blogs = bl.docs
              .map((d) => BlogItem.fromMap(_withId(d.data(), d.id)))
              .toList();
        }
        await _cacheLocal();
      } catch (e) {
        debugPrint('Firestore load failed: $e');
      }
    }
    notifyListeners();
  }

  Map<String, dynamic> _withId(Map<String, dynamic> data, String id) {
    return {...data, 'id': id};
  }

  Future<void> _cacheLocal() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
        _kBanners, jsonEncode(banners.map((e) => e.toMap()).toList()));
    await prefs.setString(
        _kServices, jsonEncode(services.map((e) => e.toMap()).toList()));
    await prefs.setString(
        _kBlogs, jsonEncode(blogs.map((e) => e.toMap()).toList()));
  }

  List<BannerItem>? _readBanners(SharedPreferences prefs) {
    final raw = prefs.getString(_kBanners);
    if (raw == null || raw.isEmpty) return null;
    try {
      return (jsonDecode(raw) as List)
          .map((e) => BannerItem.fromMap(Map<String, dynamic>.from(e as Map)))
          .toList();
    } catch (_) {
      return null;
    }
  }

  List<ServiceItem>? _readServices(SharedPreferences prefs) {
    final raw = prefs.getString(_kServices);
    if (raw == null || raw.isEmpty) return null;
    try {
      return (jsonDecode(raw) as List)
          .map((e) => ServiceItem.fromMap(Map<String, dynamic>.from(e as Map)))
          .toList();
    } catch (_) {
      return null;
    }
  }

  List<BlogItem>? _readBlogs(SharedPreferences prefs) {
    final raw = prefs.getString(_kBlogs);
    if (raw == null || raw.isEmpty) return null;
    try {
      return (jsonDecode(raw) as List)
          .map((e) => BlogItem.fromMap(Map<String, dynamic>.from(e as Map)))
          .toList();
    } catch (_) {
      return null;
    }
  }

  Future<void> saveBanner(BannerItem item, {bool isNew = false}) async {
    final index = banners.indexWhere((e) => e.id == item.id);
    if (index >= 0) {
      banners[index] = item;
    } else {
      if (banners.length >= maxBanners) return;
      banners.add(item);
    }
    if (isNew && item.id.isEmpty) banners.remove(item);
    await _writeDoc('banners', item);
    await _cacheLocal();
    notifyListeners();
  }

  Future<void> deleteBanner(String id) async {
    banners.removeWhere((e) => e.id == id);
    await _deleteDoc('banners', id);
    await _cacheLocal();
    notifyListeners();
  }

  Future<void> saveService(ServiceItem item) async {
    final index = services.indexWhere((e) => e.id == item.id);
    if (index >= 0) {
      services[index] = item;
    } else {
      services.add(item);
    }
    await _writeDoc('services', item);
    await _cacheLocal();
    notifyListeners();
  }

  Future<void> deleteService(String id) async {
    services.removeWhere((e) => e.id == id);
    await _deleteDoc('services', id);
    await _cacheLocal();
    notifyListeners();
  }

  Future<void> saveBlog(BlogItem item) async {
    final index = blogs.indexWhere((e) => e.id == item.id);
    if (index >= 0) {
      blogs[index] = item;
    } else {
      blogs.add(item);
    }
    await _writeDoc('blogs', item);
    await _cacheLocal();
    notifyListeners();
  }

  Future<void> deleteBlog(String id) async {
    blogs.removeWhere((e) => e.id == id);
    await _deleteDoc('blogs', id);
    await _cacheLocal();
    notifyListeners();
  }

  Future<void> _writeDoc(String collection, dynamic item) async {
    final db = _db;
    if (db == null) return;
    try {
      final map = item.toMap() as Map<String, dynamic>;
      final id = map['id'] as String;
      await db.collection(collection).doc(id).set(map);
    } catch (e) {
      debugPrint('Firestore save failed: $e');
    }
  }

  Future<void> _deleteDoc(String collection, String id) async {
    final db = _db;
    if (db == null) return;
    try {
      await db.collection(collection).doc(id).delete();
    } catch (e) {
      debugPrint('Firestore delete failed: $e');
    }
  }

  ServiceItem? serviceById(String id) {
    for (final s in services) {
      if (s.id == id) return s;
    }
    return null;
  }
}

final ContentRepo contentRepo = ContentRepo();
