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
      version: json['version'] as int,
      updatedAt: json['updatedAt'] as String,
      songs: (json['songs'] as List).map((e) => Song.fromJson(e)).toList(),
    );
  }

  Map<String, dynamic> toJson() => {
        'version': version,
        'updatedAt': updatedAt,
        'songs': songs.map((e) => e.toJson()).toList(),
      };
}