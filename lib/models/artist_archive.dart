import '../utils/convert.dart';
import 'song.dart';

class ArtistArchive {
  final int version;
  final String updatedAt;
  final List<Song> songs;

  ArtistArchive({
    required this.version,
    required this.updatedAt,
    required this.songs,
  });

  factory ArtistArchive.fromJson(Map<String, dynamic> json) {
    return ArtistArchive(
      version: (json['version'] as num?)?.toInt() ?? 1,
      updatedAt: (json['updatedAt'] as String?) ?? '',
      songs: asMapList(json['songs']).map(Song.fromJson).toList(),
    );
  }

  Map<String, dynamic> toJson() => {
        'version': version,
        'updatedAt': updatedAt,
        'songs': songs.map((s) => s.toJson()).toList(),
      };
}