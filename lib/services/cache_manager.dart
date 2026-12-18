import 'dart:async';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:hive/hive.dart';
import 'package:path_provider/path_provider.dart';
import '../models/song.dart';
import 'hive_init.dart';

class CacheManager {
  CacheManager._();
  static final CacheManager instance = CacheManager._();

  final Dio _dio = Dio();
  final Set<String> _downloading = {};
  Directory? _dir;

  Box get _meta => Hive.box(HiveInit.cacheMetaBox);
  Box get _settings => Hive.box(HiveInit.settingsBox);

  Future<void> init() async {
    final base = await getApplicationSupportDirectory();
    _dir = Directory('${base.path}/audio_cache');
    if (!await _dir!.exists()) {
      await _dir!.create(recursive: true);
    }
    for (final k in _meta.keys.toList()) {
      final m = Map<String, dynamic>.from(_meta.get(k) as Map);
      if (m['status'] == 'downloading') {
        m['status'] = 'notCached';
        await _meta.put(k, m);
      }
    }
  }

  String statusOf(String id) {
    final raw = _meta.get(id);
    if (raw == null) return 'notCached';
    final m = Map<String, dynamic>.from(raw as Map);
    return (m['status'] as String?) ?? 'notCached';
  }

  String? localPathIfCached(String id) {
    final raw = _meta.get(id);
    if (raw == null) return null;
    final m = Map<String, dynamic>.from(raw as Map);
    if (m['status'] != 'cached') return null;
    final p = m['path'] as String?;
    if (p == null) return null;
    return File(p).existsSync() ? p : null;
  }

  void touch(String id) {
    final raw = _meta.get(id);
    if (raw == null) return;
    final m = Map<String, dynamic>.from(raw as Map);
    m['ts'] = DateTime.now().millisecondsSinceEpoch;
    _meta.put(id, m);
  }

  Future<bool> download(Song song, String baseUrl) async {
    if (_dir == null || _downloading.contains(song.id)) return false;
    if (localPathIfCached(song.id) != null) return true;
    _downloading.add(song.id);
    await _meta.put(song.id, {'status': 'downloading'});
    final tmp = '${_dir!.path}/${song.id}.part';
    final dest = '${_dir!.path}/${song.id}.mp3';
    try {
      await _dio.download(song.absoluteAudioUrl(baseUrl), tmp);
      await File(tmp).rename(dest);
      final size = await File(dest).length();
      await _meta.put(song.id, {
        'status': 'cached',
        'path': dest,
        'size': size,
        'ts': DateTime.now().millisecondsSinceEpoch,
      });
      await _enforceLimit();
      return true;
    } catch (_) {
      await _meta.put(song.id, {'status': 'failed'});
      try {
        final f = File(tmp);
        if (await f.exists()) await f.delete();
      } catch (_) {}
      return false;
    } finally {
      _downloading.remove(song.id);
    }
  }

  void downloadInBackground(Song song, String baseUrl) {
    unawaited(download(song, baseUrl));
  }

  Future<int> totalBytes() async {
    var total = 0;
    for (final k in _meta.keys.toList()) {
      final m = Map<String, dynamic>.from(_meta.get(k) as Map);
      if (m['status'] == 'cached') {
        total += (m['size'] as num?)?.toInt() ?? 0;
      }
    }
    return total;
  }

  Future<void> _enforceLimit() async {
    final limitMb = (_settings.get('cacheLimitMb') as num?)?.toInt() ?? 500;
    final limit = limitMb * 1024 * 1024;
    final entries = <Map<String, dynamic>>[];
    var total = 0;
    for (final k in _meta.keys.toList()) {
      final m = Map<String, dynamic>.from(_meta.get(k) as Map);
      if (m['status'] == 'cached') {
        m['id'] = k;
        entries.add(m);
        total += (m['size'] as num?)?.toInt() ?? 0;
      }
    }
    if (total <= limit) return;
    entries.sort((a, b) {
      final ta = (a['ts'] as num?)?.toInt() ?? 0;
      final tb = (b['ts'] as num?)?.toInt() ?? 0;
      return ta.compareTo(tb);
    });
    for (final m in entries) {
      if (total <= (limit * 0.8).toInt()) break;
      final id = m['id'] as String;
      await deleteSong(id);
      total -= (m['size'] as num?)?.toInt() ?? 0;
    }
  }

  Future<void> deleteSong(String id) async {
    final raw = _meta.get(id);
    if (raw != null) {
      final m = Map<String, dynamic>.from(raw as Map);
      final p = m['path'] as String?;
      if (p != null) {
        try {
          final f = File(p);
          if (await f.exists()) await f.delete();
        } catch (_) {}
      }
    }
    await _meta.delete(id);
  }

  Future<void> clearAll() async {
    if (_dir != null && await _dir!.exists()) {
      await _dir!.delete(recursive: true);
      await _dir!.create(recursive: true);
    }
    await _meta.clear();
  }
}