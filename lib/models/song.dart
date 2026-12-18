import 'package:audio_service/audio_service.dart';

class Song {
  final String id;
  final String title;
  final String artist;
  final String genre;
  final String audio;
  final String cover;
  final int durationMs;

  Song({
    required this.id,
    required this.title,
    required this.artist,
    required this.genre,
    required this.audio,
    required this.cover,
    required this.durationMs,
  });

  factory Song.fromJson(Map<String, dynamic> json) {
    return Song(
      id: (json['id'] as String?) ?? '',
      title: (json['title'] as String?) ?? 'بدون عنوان',
      artist: (json['artist'] as String?) ?? 'ناشناس',
      genre: (json['genre'] as String?) ?? '',
      audio: (json['audio'] as String?) ?? '',
      cover: (json['cover'] as String?) ?? '',
      durationMs: (json['durationMs'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'artist': artist,
        'genre': genre,
        'audio': audio,
        'cover': cover,
        'durationMs': durationMs,
      };

  String absoluteAudioUrl(String baseUrl) => '$baseUrl/$audio';
  String absoluteCoverUrl(String baseUrl) => '$baseUrl/$cover';

  MediaItem toMediaItem(String baseUrl) {
    return MediaItem(
      id: id,
      title: title,
      artist: artist,
      duration: Duration(milliseconds: durationMs),
      artUri: Uri.parse(absoluteCoverUrl(baseUrl)),
    );
  }
}