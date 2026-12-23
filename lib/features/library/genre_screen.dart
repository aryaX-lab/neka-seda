import 'package:flutter/material.dart'; import 'package:provider/provider.dart';
import '../../providers/catalog_provider.dart'; import '../../providers/player_provider.dart'; import '../../widgets/song_tile.dart';
class GenreScreen extends StatelessWidget {
  final String genre; const GenreScreen({super.key,required this.genre});
  @override Widget build(BuildContext context){
    final cat=context.watch<CatalogProvider>(); final songs=cat.byGenre(genre);
    return Scaffold(appBar:AppBar(title:Text(genre)),body:songs.isEmpty?const Center(child:Text('آهنگی نیست.')):ListView(children:[Padding(padding:const EdgeInsets.all(16),child:FilledButton.icon(onPressed:()=>context.read<PlayerProvider>().playSongs(songs,0,cat.baseUrl),icon:const Icon(Icons.play_arrow_rounded),label:const Text('پخش همه'))),...songs.map((s)=>SongTile(song:s))]));
  }
}