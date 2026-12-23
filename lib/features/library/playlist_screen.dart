import '../../core/theme/app_theme.dart';
import 'package:flutter/material.dart'; import 'package:provider/provider.dart';
import '../../providers/catalog_provider.dart'; import '../../providers/library_provider.dart'; import '../../providers/player_provider.dart'; import '../../widgets/song_tile.dart'; import '../../core/icons/app_icons.dart';
class PlaylistScreen extends StatelessWidget {
  final String playlistId; const PlaylistScreen({super.key,required this.playlistId});
  @override Widget build(BuildContext context){
    final lib=context.watch<LibraryProvider>(); final cat=context.watch<CatalogProvider>(); final p=lib.byId(playlistId);
    if(p==null){return const Scaffold(body:Center(child:Text('پلی‌لیست یافت نشد.')));}
    final songs=cat.allSongs.where((s)=>p.songIds.contains(s.id)).toList();
    return Scaffold(appBar:AppBar(title:Text(p.name),actions:[IconButton(icon:const AppIcon('add',color:AppTheme.amberVivid),onPressed:()=>_add(context,cat,lib))]),
      body:songs.isEmpty?const Center(child:Text('خالی است. آهنگ اضافه کنید.')):ListView(padding:const EdgeInsets.only(bottom:170),children:[
        Padding(padding:const EdgeInsets.all(16),child:FilledButton.icon(onPressed:()=>context.read<PlayerProvider>().playSongs(songs,0,cat.baseUrl),icon:const AppIcon('play',size:18,color:Colors.white),label:const Text('پخش همه'))),
        ...songs.map((s)=>SongTile(song:s,showRemove:true,onRemove:()=>lib.removeFromPlaylist(playlistId,s.id),onTap:()=>context.read<PlayerProvider>().playSongs(songs,songs.indexOf(s),cat.baseUrl))),
      ]));
  }
  void _add(BuildContext c,CatalogProvider cat,LibraryProvider lib){ showModalBottomSheet(context:c,isScrollControlled:true,shape:const RoundedRectangleBorder(borderRadius:BorderRadius.vertical(top:Radius.circular(24))),builder:(x)=>SizedBox(height:MediaQuery.of(c).size.height*.6,child:ListView(children:cat.allSongs.map((s)=>ListTile(title:Text(s.title),subtitle:Text(s.artist),trailing:const AppIcon('add',size:18,color:AppTheme.amberVivid),onTap:(){ lib.addToPlaylist(playlistId,s); Navigator.pop(x); })).toList()))); }
}