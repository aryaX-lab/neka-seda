class Artist {
  final String id,name,cover,archive;
  Artist({required this.id,required this.name,required this.cover,required this.archive});
  factory Artist.fromJson(Map<String,dynamic> j)=>Artist(
    id:(j['id']??j['name']??'').toString(), name:(j['name']??'ناشناس').toString(),
    cover:(j['cover']??'').toString(), archive:(j['archive']??j['file']??j['json']??'').toString());
  String absoluteCoverUrl(String b)=>cover.startsWith('http')?cover:'$b/$cover';
}