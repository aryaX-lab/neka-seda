import 'package:flutter/material.dart'; import 'package:provider/provider.dart';
import '../../providers/player_provider.dart'; import '../../providers/catalog_provider.dart'; import '../../providers/library_provider.dart'; import '../../core/theme/app_theme.dart'; import '../../core/theme/liquid_glass.dart'; import '../../core/icons/app_icons.dart';
class DrivingScreen extends StatelessWidget {
  const DrivingScreen({super.key});
  @override Widget build(BuildContext context){
    final p=context.watch<PlayerProvider>(); final cat=context.read<CatalogProvider>(); final lib=context.read<LibraryProvider>();
    final road=lib.byId('road'); final roadSongs=cat.allSongs.where((s)=>road?.songIds.contains(s.id)??false).toList();
    return Scaffold(backgroundColor:AppTheme.bg,body:SafeArea(child:Padding(padding:const EdgeInsets.all(20),child:Column(children:[
      Row(mainAxisAlignment:MainAxisAlignment.spaceBetween,children:[const Text('حالت رانندگی',style:TextStyle(fontFamily:'Estedad',fontSize:26,color:AppTheme.amberVivid)),IconButton(iconSize:32,color:Colors.white70,icon:const AppIcon('close',size:28,color:Colors.white70),onPressed:()=>Navigator.pop(context))]),
      const SizedBox(height:8),
      DropdownButtonFormField<String>(initialValue:p.currentSong?.id,items:cat.allSongs.map((s)=>DropdownMenuItem(value:s.id,child:Text(s.title,overflow:TextOverflow.ellipsis))).toList(),onChanged:(v){ if(v!=null){ final i=cat.allSongs.indexWhere((s)=>s.id==v); p.playSongs(cat.allSongs,i,cat.baseUrl); } },decoration:const InputDecoration(labelText:'انتخاب آهنگ')),
      Expanded(child:Center(child:Column(mainAxisSize:MainAxisSize.min,children:[Text(p.currentSong?.title??'آهنگی پخش نمی‌شود',textAlign:TextAlign.center,style:const TextStyle(color:Colors.white,fontSize:30,fontWeight:FontWeight.w900),maxLines:2,overflow:TextOverflow.ellipsis),if(p.currentSong!=null)...[const SizedBox(height:8),Text(p.currentSong!.artist,style:const TextStyle(color:AppTheme.cream,fontSize:16))]]))),
      Glass(radius:32,blur:18,padding:const EdgeInsets.all(18),child:Directionality(textDirection:TextDirection.ltr,child:Row(mainAxisAlignment:MainAxisAlignment.spaceEvenly,children:[
        _big('prev',p.previous,false),_big(p.isPlaying?'pause':'play',p.playPause,true),_big('next',p.next,false)]))),
      const SizedBox(height:16),
      Row(mainAxisAlignment:MainAxisAlignment.spaceEvenly,children:[
        _toggle('تصادفی',p.shuffle,(){ p.toggleShuffle(); }),
        _toggle('تکرار',p.repeatMode!=AppRepeatMode.off,(){ p.cycleRepeat(); }),
      ]),
      const SizedBox(height:16),
      SizedBox(width:double.infinity,height:70,child:FilledButton.icon(onPressed:(){ if(roadSongs.isEmpty){ ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('پلی‌لیست جاده‌ای خالی است. از کتابخانه آهنگ اضافه کنید.'))); return; } p.playSongs(roadSongs,0,cat.baseUrl); },icon:const AppIcon('car',size:20,color:Colors.white),label:const Text('پخش پلی‌لیست جاده‌ای'))),
    ]))));
  }
  Widget _big(String i,VoidCallback f,bool primary)=>InkWell(borderRadius:BorderRadius.circular(64),onTap:f,child:Container(width:primary?112:88,height:primary?112:88,decoration:BoxDecoration(shape:BoxShape.circle,gradient:primary?const LinearGradient(colors:[AppTheme.amberVivid,AppTheme.goldLight]):null,color:primary?null:AppTheme.card),child:Center(child:AppIcon(i,size:primary?52:38,color:primary?AppTheme.tealDeep:Colors.white))));
  Widget _toggle(String t,bool a,VoidCallback f)=>OutlinedButton(style:OutlinedButton.styleFrom(backgroundColor:a?AppTheme.teal.withValues(alpha:.25):Colors.transparent,foregroundColor:a?AppTheme.amberVivid:Colors.white70,side:BorderSide(color:a?AppTheme.amberVivid:Colors.white24)),onPressed:f,child:Text(t));
}