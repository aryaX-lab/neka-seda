import 'package:flutter/material.dart';
import '../models/artist.dart';
import '../models/artist_archive.dart';
import '../services/data_service.dart';

class ArtistProvider extends ChangeNotifier {
  final DataService _dataService = DataService();
  List<Artist> _artists = [];
  ArtistArchive? _currentArchive;
  bool _isLoading = false;
  String? _error;

  List<Artist> get artists => _artists;
  ArtistArchive? get currentArchive => _currentArchive;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadArtists({bool force = false}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _artists = await _dataService.fetchArtists(forceRefresh: force);
    } catch (e) {
      _error = 'خطا در دریافت لیست هنرمندان';
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<void> loadArchive(String artistId, {bool force = false}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _currentArchive = await _dataService.fetchArchive(artistId, forceRefresh: force);
    } catch (e) {
      _error = 'خطا در دریافت آهنگ‌ها';
    }
    _isLoading = false;
    notifyListeners();
  }
}