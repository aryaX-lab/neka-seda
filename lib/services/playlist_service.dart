import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'hive_init.dart';
import '../models/playlist.dart';
import '../models/song.dart';
import '../utils/constants.dart';

/// Fetches, caches, and serves the remote playlist.json.
class PlaylistService extends ChangeNotifier {
  final Dio _dio = Dio(BaseOptions(
    connectTimeout: const Duration(seconds: 15),
    receiveTimeout: const Duration(seconds: 20),
  ));

  Playlist _current = Playlist.empty;
  bool _loading = false;
  String? _error;

  Playlist get current => _current;
  bool get loading => _loading;
  String? get error => _error;
  List<Song> get songs => _current.songs;

  /// Load cached playlist first so UI has data immediately.
  Future<void> loadFromCache() async {
    try {
      final raw = HiveInit.playlistBox.get('raw_json');
      if (raw is String && raw.isNotEmpty) {
        final map = jsonDecode(raw) as Map<String, dynamic>;
        _current = Playlist.fromMap(map);
        notifyListeners();
      }
    } catch (_) {
      // ignore corrupt cache
    }
  }

  /// Refresh from network using [effectiveBaseUrl]. If [useHostBaseUrl] is true
  /// we trust the playlist's own baseUrl field; otherwise we override with the
  /// user-configured host.
  Future<void> refresh({required String effectiveBaseUrl}) async {
    _loading = true;
    _error = null;
    notifyListeners();

    final url = '$effectiveBaseUrl/playlist.json';
    try {
      final resp = await _dio.get<dynamic>(url);
      final data = resp.data;
      if (data is! Map) {
        throw Exception('Invalid playlist format');
      }
      final parsed = Playlist.fromMap(Map<String, dynamic>.from(data));

      // Compare version to avoid unnecessary writes.
      final cachedVersion =
          HiveInit.playlistBox.get(AppConstants.keyPlaylistVersion);
      final sameVersion = cachedVersion == parsed.version;

      // Always store the latest JSON so future launches work offline.
      await HiveInit.playlistBox.put('raw_json', jsonEncode(data));
      await HiveInit.playlistBox.put(
          AppConstants.keyPlaylistVersion, parsed.version);
      await HiveInit.playlistBox.put(
          AppConstants.keyLastUpdated, DateTime.now().toIso8601String());

      _current = parsed;
      if (!sameVersion) notifyListeners();
      _loading = false;
      notifyListeners();
    } on DioException catch (e) {
      _error = _friendlyError(e);
      _loading = false;
      notifyListeners();
    } catch (e) {
      _error = 'خطا در دریافت لیست آهنگ‌ها';
      _loading = false;
      notifyListeners();
    }
  }

  String _friendlyError(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return 'اتصال برقرار نشد. از اینترنت خود مطمئن شوید.';
      case DioExceptionType.badResponse:
        final code = e.response?.statusCode ?? 0;
        if (code == 404) return 'فایل playlist.json پیدا نشد (۴۰۴).';
        if (code == 403) return 'دسترسی به سرور مجاز نیست (۴۰۳).';
        return 'خطای سرور: $code';
      case DioExceptionType.cancel:
        return 'درخواست لغو شد.';
      default:
        return 'خطا در دریافت لیست آهنگ‌ها. از نسخه ذخیره‌شده استفاده می‌شود.';
    }
  }

  List<Song> songsByGenre(String genreKey) =>
      _current.songs.where((s) => s.genre == genreKey).toList();

  Song? findById(String id) {
    for (final s in _current.songs) {
      if (s.id == id) return s;
    }
    return null;
  }
}