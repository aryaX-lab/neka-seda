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
    return Artist(
      id: json['id'] as String,
      name: json['name'] as String,
      photo: json['photo'] as String,
      archiveUrl: json['archiveUrl'] as String,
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