import 'package:flutter/foundation.dart';
import '../models/song.dart';
import '../services/playlist_service.dart';
import '../services/settings_service.dart';

class PlaylistProvider extends ChangeNotifier {
  final PlaylistService service;
  final SettingsService settings;

  PlaylistProvider(this.service, this.settings) {
    service.addListener(notifyListeners);
  }

  List<Song> get songs => service.songs;
  bool get loading => service.loading;
  String? get error => service.error;
  String get baseUrl => settings.baseUrl;

  List<Song> byGenre(String g) => service.songsByGenre(g);
  Song? byId(String id) => service.findById(id);

  Future<void> refresh() async {
    await service.refresh(effectiveBaseUrl: settings.baseUrl);
  }

  Future<void> loadCache() async {
    await service.loadFromCache();
  }
}