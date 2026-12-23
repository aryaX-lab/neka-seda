import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:hive/hive.dart';
import '../models/song.dart';
import '../models/artist.dart';
import '../services/data_service.dart';
import '../core/constants/app_constants.dart';

class CatalogProvider extends ChangeNotifier {
  final DataService _svc = DataService();
  List<Artist> artists = [];
  Map<String, List<Song>> byArtist = {};
  List<Song> allSongs = [];
  bool loading = false;
  bool offline = false;
  String? error;
  String baseUrl = AppConstants.defaultBaseUrl;

  String _friendly(Object e) {
    if (e is DioException) {
      switch (e.type) {
        case DioExceptionType.connectionTimeout:
        case DioExceptionType.sendTimeout:
        case DioExceptionType.receiveTimeout:
        case DioExceptionType.connectionError:
          return 'اتصال برقرار نشد. اینترنت خود را بررسی کنید و دوباره تلاش کنید.';
        case DioExceptionType.badResponse:
          return 'فایل فهرست روی هاست یافت نشد (${e.response?.statusCode}).';
        default:
          return 'خطا در دریافت فهرست. دوباره تلاش کنید.';
      }
    }
    return 'خطا در دریافت فهرست. دوباره تلاش کنید.';
  }

  Future<void> load() async {
    loading = true; error = null; offline = false; notifyListeners();
    try {
      artists = await _svc.fetchIndex(baseUrl);
      byArtist = {}; allSongs = [];
      for (final a in artists) {
        final s = await _svc.fetchArchive(baseUrl, a.archive);
        byArtist[a.id] = s; allSongs.addAll(s);
      }
      await _saveCache();
      if (allSongs.isEmpty) error = 'فهرست خالی است.';
    } catch (e) {
      final cached = await _loadCache();
      if (cached) { offline = true; error = null; }
      else { error = _friendly(e); }
    }
    loading = false; notifyListeners();
  }

  Future<void> _saveCache() async {
    try {
      final box = await Hive.openBox('catalog');
      await box.put('artists', artists.map((a) => a.toJson()).toList());
      await box.put('songs', allSongs.map((s) => s.toJson()).toList());
    } catch (e) { /* cache optional */ }
  }

  Future<bool> _loadCache() async {
    try {
      final box = await Hive.openBox('catalog');
      final al = box.get('artists'); final sl = box.get('songs');
      if (al is List && sl is List && sl.isNotEmpty) {
        artists = al.map((e) => Artist.fromJson(Map<String, dynamic>.from(e as Map))).toList();
        allSongs = sl.map((e) => Song.fromJson(Map<String, dynamic>.from(e as Map))).toList();
        byArtist = {};
        for (final a in artists) { byArtist[a.id] = allSongs.where((s)=>s.artist==a.name).toList(); }
        return true;
      }
    } catch (e) { /* no cache */ }
    return false;
  }

  List<Song> byGenre(String g) => allSongs.where((s) => s.genre == g).toList();
  List<Song> search(String q) {
    final t = q.trim().toLowerCase();
    if (t.isEmpty) return [];
    return allSongs.where((s) => s.title.toLowerCase().contains(t) || s.artist.toLowerCase().contains(t)).toList();
  }
}