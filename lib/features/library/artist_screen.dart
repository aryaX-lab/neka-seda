import 'package:flutter/material.dart'; import 'package:provider/provider.dart';
import '../../providers/catalog_provider.dart'; import '../../providers/player_provider.dart'; import '../../widgets/song_tile.dart'; import '../../widgets/cover_image.dart'; import '../../core/utils/formatters.dart';
class ArtistScreen extends StatelessWidget {
  final String artistId; const ArtistScreen({super.key,required this.artistId});
  @override Widget build(BuildContext context){
    final cat=context.watch<CatalogProvider>(); final a=cat.artists.firstWhere((e)=>e.id==artistId,orElse:()=>cat.artists.first); final songs=cat.byArtist[a.id]??[];
    return Scaffold(appBar:AppBar(title:Text(a.name)),body:ListView(padding:const EdgeInsets.all(16),children:[
      Center(child:CoverImage(url:a.absoluteCoverUrl(cat.baseUrl),size:140,radius:70)), const SizedBox(height:12),
      Center(child:Text(a.name,style:const TextStyle(fontFamily:'Estedad',fontSize:24))), Center(child:Text('${FaNum.count(songs.length)} آهنگ',style:const TextStyle(color:Colors.white70))), const SizedBox(height:16),
      SizedBox(width:double.infinity,child:FilledButton.icon(onPressed:()=>context.read<PlayerProvider>().playSongs(songs,0,cat.baseUrl),icon:const Icon(Icons.play_arrow_rounded),label:const Text('پخش همه'))), const SizedBox(height:12),
      ...songs.map((s)=>SongTile(song:s)),
    ]));
  }
}