import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/artist.dart';
import '../models/artist_archive.dart';
import '../utils/constants.dart';
import 'hive_init.dart';

class DataService {
  final Dio _dio = Dio();
  final _indexBox = Hive.box(HiveInit.indexBox);
  final _archivesBox = Hive.box(HiveInit.archivesBox);

  String get baseUrl => Hive.box(HiveInit.settingsBox).get('baseUrl', defaultValue: AppConstants.defaultBaseUrl);

  Future<List<Artist>> fetchArtists({bool forceRefresh = false}) async {
    try {
      final response = await _dio.get('$baseUrl/index.json');
      final data = response.data;
      final newVersion = data['version'] as int;
      final cachedVersion = _indexBox.get('version', defaultValue: 0);

      if (!forceRefresh && newVersion <= cachedVersion && _indexBox.containsKey('artists')) {
        final cachedList = _indexBox.get('artists') as List;
        return cachedList.map((e) => Artist.fromJson(e)).toList();
      }

      final artists = (data['artists'] as List).map((e) => Artist.fromJson(e)).toList();
      _indexBox.put('version', newVersion);
      _indexBox.put('artists', artists.map((e) => e.toJson()).toList());
      return artists;
    } catch (e) {
      if (_indexBox.containsKey('artists')) {
        final cachedList = _indexBox.get('artists') as List;
        return cachedList.map((e) => Artist.fromJson(e)).toList();
      }
      rethrow;
    }
  }

  Future<ArtistArchive> fetchArchive(String artistId, {bool forceRefresh = false}) async {
    try {
      final response = await _dio.get('$baseUrl/artists/$artistId.json');
      final data = response.data;
      final newVersion = data['version'] as int;
      final cacheKey = 'archive_$artistId';
      final cachedVersion = _archivesBox.get('${cacheKey}_version', defaultValue: 0);

      if (!forceRefresh && newVersion <= cachedVersion && _archivesBox.containsKey(cacheKey)) {
        return ArtistArchive.fromJson(_archivesBox.get(cacheKey));
      }

      final archive = ArtistArchive.fromJson(data);
      _archivesBox.put('${cacheKey}_version', newVersion);
      _archivesBox.put(cacheKey, archive.toJson());
      return archive;
    } catch (e) {
      final cacheKey = 'archive_$artistId';
      if (_archivesBox.containsKey(cacheKey)) {
        return ArtistArchive.fromJson(_archivesBox.get(cacheKey));
      }
      rethrow;
    }
  }
}