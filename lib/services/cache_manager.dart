import 'dart:io';
import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'hive_init.dart';

class CacheManager {
  final Dio _dio = Dio();
  final _cacheBox = Hive.box(HiveInit.settingsBox);

  Future<String?> getCachedPath(String url) async {
    final fileName = url.hashCode.toString();
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/$fileName');
    if (await file.exists()) {
      return file.path;
    }
    return null;
  }

  Future<String?> downloadAndCache(String url) async {
    try {
      final fileName = url.hashCode.toString();
      final dir = await getTemporaryDirectory();
      final filePath = '${dir.path}/$fileName';
      
      await _dio.download(url, filePath);
      _checkCacheLimit();
      return filePath;
    } catch (e) {
      return null;
    }
  }

  Future<void> _checkCacheLimit() async {
    final maxMb = _cacheBox.get('cacheLimitMb', defaultValue: 500) as int;
    final dir = await getTemporaryDirectory();
    final files = await dir.list().toList();
    int totalSize = 0;
    final fileInfos = <File, int>{};

    for (final f in files) {
      if (f is File) {
        final size = await f.length();
        totalSize += size;
        fileInfos[f] = size;
      }
    }

    final maxBytes = maxMb * 1024 * 1024;
    if (totalSize > maxBytes) {
      final sorted = fileInfos.entries.toList()..sort((a, b) => a.key.lastModifiedSync().compareTo(b.key.lastModifiedSync()));
      for (final entry in sorted) {
        await entry.key.delete();
        totalSize -= entry.value;
        if (totalSize <= maxBytes * 0.8) break; // Keep 20% buffer
      }
    }
  }

  Future<void> clearCache() async {
    final dir = await getTemporaryDirectory();
    await dir.delete(recursive: true);
    await dir.create();
  }
}