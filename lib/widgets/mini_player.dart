import 'package:flutter/material.dart'; import 'package:provider/provider.dart';
import '../providers/player_provider.dart'; import '../providers/catalog_provider.dart'; import '../core/theme/liquid_glass.dart'; import '../core/utils/formatters.dart'; import '../core/utils/haptics.dart'; import '../core/icons/app_icons.dart'; import 'cover_image.dart';
class MiniPlayer extends StatelessWidget {
  const MiniPlayer({super.key});
  @override
  Widget build(BuildContext context){
    final player=context.watch<PlayerProvider>(); final song=player.currentSong; if(song==null){return const SizedBox.shrink();}
    final cat=context.read<CatalogProvider>(); final dur=player.duration;
    return RepaintBoundary(child:Container(margin:const EdgeInsets.fromLTRB(12,0,12,8),child:Glass(radius:26,blur:24,padding:const EdgeInsets.all(10),child:Material(color:Colors.transparent,child:InkWell(borderRadius:BorderRadius.circular(26),onTap:(){ Haptics.medium(); Navigator.pushNamed(context,'/now_playing'); },child:Row(children:[
      CoverImage(url:song.absoluteCoverUrl(cat.baseUrl),size:48,radius:14), const SizedBox(width:12),
      Expanded(child:Column(mainAxisAlignment:MainAxisAlignment.center,crossAxisAlignment:CrossAxisAlignment.start,children:[
        Text(song.title,maxLines:1,overflow:TextOverflow.ellipsis,style:const TextStyle(fontWeight:FontWeight.w800)),
        const SizedBox(height:2), Text(song.artist,maxLines:1,overflow:TextOverflow.ellipsis,style:const TextStyle(fontSize:11,color:Colors.white70)),
        const SizedBox(height:4),
        StreamBuilder<Duration>(stream:player.handler.player.positionStream,initialData:player.position,builder:(c,snap){ final pos=snap.data??Duration.zero; final max=dur.inMilliseconds<=0?1:dur.inMilliseconds; final v=pos.inMilliseconds.clamp(0,max).toDouble()/max;
          return Column(children:[ClipRRect(borderRadius:BorderRadius.circular(4),child:LinearProgressIndicator(value:v,minHeight:3,backgroundColor:Colors.black26)),const SizedBox(height:3),
            Directionality(textDirection:TextDirection.ltr,child:Row(mainAxisAlignment:MainAxisAlignment.spaceBetween,children:[Text(FaNum.duration(pos),style:const TextStyle(fontSize:9,color:Colors.white54)),Text(FaNum.duration(dur),style:const TextStyle(fontSize:9,color:Colors.white54))]))]); }),
      ])),
      Directionality(textDirection:TextDirection.ltr,child:Row(mainAxisSize:MainAxisSize.min,children:[
        IconButton(icon:const AppIcon('prev',size:22),onPressed:(){ Haptics.light(); player.previous(); }),
        IconButton(icon:AppIcon(player.isPlaying?'pause':'play',size:30,color:Colors.white),onPressed:(){ Haptics.medium(); player.playPause(); }),
        IconButton(icon:const AppIcon('next',size:22),onPressed:(){ Haptics.light(); player.next(); }),
      ])),
    ]))))));
  }
}