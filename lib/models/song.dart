class Song {
  final String id,title,artist,genre,audio,cover; final int durationMs;
  Song({required this.id,required this.title,required this.artist,required this.genre,required this.audio,required this.cover,required this.durationMs});
  factory Song.fromJson(Map<String,dynamic> j)=>Song(
    id:(j['id']??'').toString(), title:(j['title']??'بدون عنوان').toString(), artist:(j['artist']??'ناشناس').toString(),
    genre:(j['genre']??'').toString(), audio:(j['audio']??'').toString(), cover:(j['cover']??'').toString(),
    durationMs:(j['durationMs']??j['duration']??0) is int ? (j['durationMs']??j['duration']??0) as int : int.tryParse('${j['durationMs']??j['duration']??0}')??0);
  Map<String,dynamic> toJson()=>{'id':id,'title':title,'artist':artist,'genre':genre,'audio':audio,'cover':cover,'durationMs':durationMs};
  String absoluteAudioUrl(String b)=>audio.startsWith('http')?audio:'$b/$audio';
  String absoluteCoverUrl(String b)=>cover.startsWith('http')?cover:'$b/$cover';
}