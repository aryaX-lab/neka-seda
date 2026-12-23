class Artist {
  final String id, name, cover, archive;
  Artist({required this.id, required this.name, required this.cover, required this.archive});
  factory Artist.fromJson(Map<String, dynamic> j) => Artist(
        id: (j['id'] ?? j['name'] ?? '').toString(),
        name: (j['name'] ?? 'ناشناس').toString(),
        cover: (j['photo'] ?? j['cover'] ?? '').toString(),
        archive: (j['archiveUrl'] ?? j['archive'] ?? j['file'] ?? '').toString(),
      );
  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'photo': cover, 'archiveUrl': archive};
  String absoluteCoverUrl(String b) => cover.startsWith('http') ? cover : '$b/$cover';
}