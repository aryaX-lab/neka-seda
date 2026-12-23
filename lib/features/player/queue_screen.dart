import 'package:flutter/material.dart'; import 'package:provider/provider.dart';
import '../../providers/player_provider.dart'; import '../../providers/catalog_provider.dart'; import '../../core/theme/app_theme.dart'; import '../../core/utils/formatters.dart'; import '../../core/icons/app_icons.dart'; import '../../widgets/cover_image.dart';
class QueueScreen extends StatelessWidget {
  const QueueScreen({super.key});
  @override Widget build(BuildContext context){
    final p=context.watch<PlayerProvider>(); final cat=context.read<CatalogProvider>(); final q=p.queue;
    return Scaffold(appBar:AppBar(title:const Text('صف پخش'),actions:[IconButton(icon:const AppIcon('add',color:AppTheme.amberVivid),onPressed:()=>_add(context,cat,p))]),
      body:q.isEmpty?const Center(child:Text('صف خالی است.')):ReorderableListView.builder(itemCount:q.length,onReorderItem:(o,n)=>p.reorder(o,n),itemBuilder:(c,i){ final s=q[i]; final cur=p.currentSong?.id==s.id;
        return ListTile(key:ValueKey('q${s.id}$i'),leading:Row(mainAxisSize:MainAxisSize.min,children:[const AppIcon('drag',size:18,color:Colors.white38),const SizedBox(width:8),CoverImage(url:s.absoluteCoverUrl(cat.baseUrl),size:44,radius:10)]),
          title:Text(s.title,style:TextStyle(fontWeight:cur?FontWeight.w800:FontWeight.w600,color:cur?AppTheme.amberVivid:Colors.white)),subtitle:Text('${s.artist} • ${FaNum.duration(Duration(milliseconds:p.durationMsOf(s)))}'),
          trailing:IconButton(icon:const AppIcon('close',size:18,color:Colors.white54),onPressed:()=>p.removeAt(i)),onTap:()=>p.playAt(i)); }));
  }
  void _add(BuildContext c,CatalogProvider cat,PlayerProvider p){ showModalBottomSheet(context:c,isScrollControlled:true,shape:const RoundedRectangleBorder(borderRadius:BorderRadius.vertical(top:Radius.circular(24))),builder:(x)=>SizedBox(height:MediaQuery.of(c).size.height*.6,child:ListView(children:cat.allSongs.map((s)=>ListTile(leading:CoverImage(url:s.absoluteCoverUrl(cat.baseUrl),size:40,radius:8),title:Text(s.title),subtitle:Text(s.artist),trailing:const AppIcon('add',size:18,color:AppTheme.amberVivid),onTap:(){ p.addToQueue(s); Navigator.pop(x); })).toList()))); }
}