class Artist {
  final String id;
  final String name;
  final String photo;
  final String archiveUrl;

  Artist({
    required this.id,
    required this.name,
    required this.photo,
    required this.archiveUrl,
  });

  factory Artist.fromJson(Map<String, dynamic> json) {
    final id = (json['id'] as String?) ?? '';
    return Artist(
      id: id,
      name: (json['name'] as String?) ?? 'ناشناس',
      photo: (json['photo'] as String?) ?? '',
      archiveUrl: (json['archiveUrl'] as String?) ?? 'artists/$id.json',
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'photo': photo,
        'archiveUrl': archiveUrl,
      };

  String absolutePhotoUrl(String baseUrl) => '$baseUrl/$photo';
}