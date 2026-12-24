class Playlist {
  final String id;
  String name;
  List<String> songIds;
  Playlist({required this.id, required this.name, required this.songIds});
  factory Playlist.fromJson(Map<String, dynamic> j) => Playlist(
    id: (j['id'] ?? '').toString(),
    name: (j['name'] ?? '').toString(),
    songIds: List<String>.from((j['songIds'] ?? []) as List),
  );
  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'songIds': songIds};
}