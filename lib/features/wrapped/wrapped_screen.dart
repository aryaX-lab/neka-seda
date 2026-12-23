import 'package:flutter/material.dart';
import '../../services/stats_service.dart'; import '../../core/theme/app_theme.dart'; import '../../core/utils/formatters.dart';
class WrappedScreen extends StatelessWidget {
  const WrappedScreen({super.key});
  @override Widget build(BuildContext context){
    final top=StatsService.top(); final total=top.fold<int>(0,(s,m)=>s+((m['plays']??0) as num).toInt());
    final hours=(StatsService.totalMs()/3600000).toStringAsFixed(1);
    return Scaffold(appBar:AppBar(title:const Text('Wrapped')),body:ListView(padding:const EdgeInsets.all(24),children:[
      const Center(child:Text('آمار سال تو',style:TextStyle(fontFamily:'Estedad',fontSize:34,color:AppTheme.amberVivid))), const SizedBox(height:24),
      _stat('کل پخش‌ها',FaNum.count(total),Icons.play_circle_rounded,AppTheme.amberVivid), const SizedBox(height:12),
      _stat('ساعت گوش دادن',FaNum.fa(hours),Icons.schedule_rounded,AppTheme.teal), const SizedBox(height:12),
      _stat('آهنگ‌های منحصر',FaNum.count(top.length),Icons.music_note_rounded,AppTheme.lagoon), const SizedBox(height:24),
      const Text('برترین‌های تو',style:TextStyle(fontFamily:'Estedad',fontSize:20,color:AppTheme.amberVivid)), const SizedBox(height:12),
      ...top.take(5).toList().asMap().entries.map((e)=>Container(margin:const EdgeInsets.only(bottom:10),padding:const EdgeInsets.all(14),decoration:BoxDecoration(borderRadius:BorderRadius.circular(20),color:AppTheme.card),child:Row(children:[CircleAvatar(backgroundColor:AppTheme.amberVivid,child:Text('${e.key+1}',style:const TextStyle(color:AppTheme.tealDeep,fontWeight:FontWeight.w900))),const SizedBox(width:12),Expanded(child:Text(e.value['title'] as String,maxLines:1,overflow:TextOverflow.ellipsis)),Text(FaNum.count((e.value['plays'] as num).toInt()))]))),
    ]));
  }
  Widget _stat(String t,String v,IconData i,Color c)=>Container(padding:const EdgeInsets.all(18),decoration:BoxDecoration(borderRadius:BorderRadius.circular(24),gradient:LinearGradient(colors:[c.withValues(alpha:.3),c.withValues(alpha:.1)]),border:Border.all(color:c.withValues(alpha:.5))),child:Row(children:[Icon(i,size:36,color:c),const SizedBox(width:14),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(t,style:TextStyle(color:c,fontSize:13)),Text(v,style:const TextStyle(color:Colors.white,fontSize:26,fontWeight:FontWeight.w900))]))]));
}