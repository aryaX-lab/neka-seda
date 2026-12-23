import 'package:flutter/material.dart'; import 'package:provider/provider.dart';
import '../models/song.dart'; import '../providers/player_provider.dart'; import '../providers/library_provider.dart'; import '../providers/catalog_provider.dart'; import '../providers/settings_provider.dart'; import '../services/cache_manager.dart'; import '../core/theme/app_theme.dart'; import '../core/utils/formatters.dart'; import '../core/utils/haptics.dart'; import 'cover_image.dart';
class SongTile extends StatelessWidget {
  final Song song; final VoidCallback? onTap;
  const SongTile({super.key,required this.song,this.onTap});
  @override
  Widget build(BuildContext context){
    final lib=context.watch<LibraryProvider>(); final cat=context.read<CatalogProvider>(); final st=context.read<SettingsProvider>();
    final fav=lib.isFavorite(song.id); final cached=CacheManager.instance.statusOf(song.id)=='cached';
    return ListTile(
      onTap:onTap??(){ Haptics.light(); context.read<PlayerProvider>().playSongs([song],0,cat.baseUrl); },
      leading:CoverImage(url:song.absoluteCoverUrl(cat.baseUrl)),
      title:Text(song.title,maxLines:1,overflow:TextOverflow.ellipsis,style:const TextStyle(fontWeight:FontWeight.w700)),
      subtitle:Text('${song.artist} • ${FaNum.duration(Duration(milliseconds:song.durationMs))}',maxLines:1,overflow:TextOverflow.ellipsis),
      trailing:Row(mainAxisSize:MainAxisSize.min,children:[
        if(cached)const Icon(Icons.offline_pin_rounded,size:18,color:AppTheme.lagoon),
        IconButton(icon:Icon(fav?Icons.favorite_rounded:Icons.favorite_border_rounded,color:fav?AppTheme.danger:Colors.white54,size:20),onPressed:(){ Haptics.favorite(); lib.toggleFavorite(song,autoCache:st.autoCacheFav,baseUrl:cat.baseUrl); }),
      ]),
    );
  }
}