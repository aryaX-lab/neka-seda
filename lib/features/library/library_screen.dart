import '../../core/theme/app_theme.dart';
import 'package:flutter/material.dart'; import 'package:provider/provider.dart';
import '../../providers/catalog_provider.dart'; import '../../providers/library_provider.dart'; import '../../widgets/song_tile.dart'; import '../../widgets/empty_state.dart'; import '../../core/utils/haptics.dart'; import '../../core/utils/formatters.dart'; import '../../core/icons/app_icons.dart';
class LibraryScreen extends StatefulWidget { const LibraryScreen({super.key}); @override State<LibraryScreen> createState()=>_LibraryScreenState(); }
class _LibraryScreenState extends State<LibraryScreen> with SingleTickerProviderStateMixin {
  late final TabController _t=TabController(length:3,vsync:this);
  @override void dispose(){ _t.dispose(); super.dispose(); }
  @override Widget build(BuildContext context){
    final cat=context.watch<CatalogProvider>(); final lib=context.watch<LibraryProvider>();
    final songs=List.of(cat.allSongs); final favSongs=songs.where((s)=>lib.isFavorite(s.id)).toList();
    return Scaffold(appBar:AppBar(title:const Text('کتابخانه'),bottom:TabBar(controller:_t,tabs:const [Tab(text:'آهنگ‌ها'),Tab(text:'علاقه‌مندی‌ها'),Tab(text:'پلی‌لیست‌ها')])),
      body:TabBarView(controller:_t,children:[
        cat.loading?const Center(child:CircularProgressIndicator()):cat.error!=null?EmptyState(icon:Icons.cloud_off_rounded,text:cat.error!):songs.isEmpty?const EmptyState(icon:Icons.music_note_rounded,text:'هنوز آهنگی نیست.'):ListView(padding:const EdgeInsets.only(bottom:170),children:songs.map((s)=>SongTile(song:s)).toList()),
        favSongs.isEmpty?const EmptyState(icon:Icons.favorite_border_rounded,text:'هنوز آهنگی را نشان نکرده‌اید.'):ListView(padding:const EdgeInsets.only(bottom:170),children:favSongs.map((s)=>SongTile(song:s)).toList()),
        Column(children:[Padding(padding:const EdgeInsets.all(16),child:FilledButton.icon(onPressed:(){ Haptics.selection(); _create(context); },icon:const AppIcon('add',size:18,color:Colors.white),label:const Text('ساخت پلی‌لیست جدید'))),
          Expanded(child:lib.playlists.isEmpty?const EmptyState(icon:Icons.playlist_play_rounded,text:'پلی‌لیستی موجود نیست.'):ListView(padding:const EdgeInsets.only(bottom:170),children:lib.playlists.map((p)=>ListTile(leading:const AppIcon('library',color:AppTheme.lagoon),title:Text(p.name),subtitle:Text('${FaNum.count(p.songIds.length)} آهنگ'),trailing:IconButton(icon:const AppIcon('trash',size:18,color:Colors.white54),onPressed:()=>lib.deletePlaylist(p.id)),onTap:()=>Navigator.pushNamed(context,'/playlist',arguments:p.id))).toList()))]),
      ]));
  }
  void _create(BuildContext c){ final ctrl=TextEditingController(); showDialog(context:c,builder:(x)=>AlertDialog(title:const Text('پلی‌لیست جدید'),content:TextField(controller:ctrl,autofocus:true),actions:[TextButton(onPressed:()=>Navigator.pop(x),child:const Text('لغو')),FilledButton(onPressed:(){ if(ctrl.text.trim().isNotEmpty){ c.read<LibraryProvider>().createPlaylist(ctrl.text.trim()); Navigator.pop(x); } },child:const Text('ساخت'))])); }
}