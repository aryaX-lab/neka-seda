/// A user-created playlist stored locally.
class UserPlaylist {
  final String id;
  final String name;
  final List<String> songIds;
  final DateTime createdAt;

  const UserPlaylist({
    required this.id,
    required this.name,
    required this.songIds,
    required this.createdAt,
  });

  factory UserPlaylist.fromMap(Map<String, dynamic> map) {
    final ids = <String>[];
    final raw = map['songIds'];
    if (raw is List) {
      for (final v in raw) {
        ids.add(v.toString());
      }
    }
    return UserPlaylist(
      id: (map['id'] ?? '').toString(),
      name: (map['name'] ?? '').toString(),
      songIds: ids,
      createdAt: DateTime.tryParse('${map['createdAt']}') ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'songIds': songIds,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  UserPlaylist copyWith({
    String? name,
    List<String>? songIds,
  }) {
    return UserPlaylist(
      id: id,
      name: name ?? this.name,
      songIds: songIds ?? this.songIds,
      createdAt: createdAt,
    );
  }
}