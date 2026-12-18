import 'song.dart';

/// Parsed representation of playlist.json.
class Playlist {
  final int version;
  final String updatedAt;
  final String baseUrl;
  final List<Song> songs;

  const Playlist({
    required this.version,
    required this.updatedAt,
    required this.baseUrl,
    required this.songs,
  });

  factory Playlist.fromMap(Map<String, dynamic> map) {
    final rawSongs = map['songs'];
    final list = <Song>[];
    if (rawSongs is List) {
      for (final item in rawSongs) {
        if (item is Map) {
          list.add(Song.fromMap(Map<String, dynamic>.from(item)));
        }
      }
    }
    return Playlist(
      version: (map['version'] is num)
          ? (map['version'] as num).toInt()
          : int.tryParse('${map['version']}') ?? 1,
      updatedAt: (map['updatedAt'] ?? '').toString(),
      baseUrl: (map['baseUrl'] ?? '').toString(),
      songs: list,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'version': version,
      'updatedAt': updatedAt,
      'baseUrl': baseUrl,
      'songs': songs.map((s) => s.toMap()).toList(),
    };
  }

  Playlist copyWith({
    int? version,
    String? updatedAt,
    String? baseUrl,
    List<Song>? songs,
  }) {
    return Playlist(
      version: version ?? this.version,
      updatedAt: updatedAt ?? this.updatedAt,
      baseUrl: baseUrl ?? this.baseUrl,
      songs: songs ?? this.songs,
    );
  }

  static const empty =
      Playlist(version: 0, updatedAt: '', baseUrl: '', songs: []);
}