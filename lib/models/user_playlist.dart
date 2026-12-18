import '../utils/convert.dart';
import 'song.dart';

class UserPlaylist {
  final String id;
  final String name;
  final List<Song> songs;

  UserPlaylist({required this.id, required this.name, required this.songs});

  factory UserPlaylist.fromStorage(String id, dynamic raw) {
    final m = asMap(raw);
    return UserPlaylist(
      id: id,
      name: (m['name'] as String?) ?? 'بدون نام',
      songs: asMapList(m['songs']).map(Song.fromJson).toList(),
    );
  }

  Map<String, dynamic> toStorage() => {
        'name': name,
        'songs': songs.map((s) => s.toJson()).toList(),
      };
}