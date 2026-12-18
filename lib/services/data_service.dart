import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:hive/hive.dart';
import '../models/artist.dart';
import '../models/artist_archive.dart';
import '../utils/constants.dart';
import '../utils/convert.dart';
import 'hive_init.dart';

class DataService {
  final Dio _dio = Dio(BaseOptions(
    connectTimeout: const Duration(seconds: 15),
    receiveTimeout: const Duration(seconds: 30),
  ));

  Box get _settings => Hive.box(HiveInit.settingsBox);
  Box get _index => Hive.box(HiveInit.indexBox);
  Box get _archives => Hive.box(HiveInit.archivesBox);

  String get baseUrl {
    final v = _settings.get('baseUrl');
    if (v is String && v.trim().isNotEmpty) {
      return v.trim().replaceAll(RegExp(r'/+$'), '');
    }
    return AppConstants.defaultBaseUrl;
  }

  dynamic _decode(dynamic raw) {
    if (raw is String) return jsonDecode(raw);
    return raw;
  }

  Future<List<Artist>> fetchArtists({bool forceRefresh = false}) async {
    try {
      final res = await _dio.get('$baseUrl/index.json');
      final data = asMap(_decode(res.data));
      final version = (data['version'] as num?)?.toInt() ?? 1;
      final cachedVersion = (_index.get('version') as num?)?.toInt() ?? 0;
      final cachedRaw = _index.get('artists');
      if (!forceRefresh && cachedRaw != null && version <= cachedVersion) {
        return asMapList(cachedRaw).map(Artist.fromJson).toList();
      }
      final artists = asMapList(data['artists']).map(Artist.fromJson).toList();
      await _index.put('version', version);
      await _index.put('artists', artists.map((a) => a.toJson()).toList());
      return artists;
    } catch (_) {
      final cachedRaw = _index.get('artists');
      if (cachedRaw != null) {
        return asMapList(cachedRaw).map(Artist.fromJson).toList();
      }
      rethrow;
    }
  }

  Future<ArtistArchive> fetchArchive(Artist artist, {bool forceRefresh = false}) async {
    final key = artist.id;
    try {
      final res = await _dio.get('$baseUrl/${artist.archiveUrl}');
      final data = asMap(_decode(res.data));
      final version = (data['version'] as num?)?.toInt() ?? 1;
      final cachedVersion = (_archives.get('${key}_version') as num?)?.toInt() ?? 0;
      final cachedRaw = _archives.get(key);
      if (!forceRefresh && cachedRaw != null && version <= cachedVersion) {
        return ArtistArchive.fromJson(asMap(cachedRaw));
      }
      final archive = ArtistArchive.fromJson(data);
      await _archives.put('${key}_version', version);
      await _archives.put(key, archive.toJson());
      return archive;
    } catch (_) {
      final cachedRaw = _archives.get(key);
      if (cachedRaw != null) {
        return ArtistArchive.fromJson(asMap(cachedRaw));
      }
      rethrow;
    }
  }
}