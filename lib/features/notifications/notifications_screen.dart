import 'package:flutter/material.dart'; import 'package:provider/provider.dart';
import '../../services/notifications.dart'; import '../../widgets/empty_state.dart'; import '../../core/theme/app_theme.dart'; import '../../core/icons/app_icons.dart';
class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});
  @override Widget build(BuildContext context){
    final n=context.watch<Notify>(); final l=n.list();
    return Scaffold(appBar:AppBar(title:const Text('مرکز اعلان‌ها'),actions:[IconButton(icon:const AppIcon('trash',color:AppTheme.amberVivid),onPressed:n.clear)]),
      body:l.isEmpty?const EmptyState(icon:Icons.notifications_off_rounded,text:'اعلانی نیست.'):ListView(children:l.map((m)=>Dismissible(key:ValueKey(m['id']),direction:DismissDirection.endToStart,background:Container(color:AppTheme.danger,alignment:Alignment.centerRight,child:const Padding(padding:EdgeInsets.only(right:20),child:AppIcon('trash',color:Colors.white))),onDismissed:(_)=>n.remove(m['id'] as String),
        child:ListTile(leading:AppIcon(m['type']=='error'?'close':m['type']=='success'?'check':'info',color:m['type']=='error'?AppTheme.danger:m['type']=='success'?AppTheme.success:AppTheme.lagoon),title:Text(m['title'] as String,style:TextStyle(fontWeight:m['read']==true?FontWeight.w400:FontWeight.w800)),subtitle:Text(m['body'] as String),onTap:(){ n.remove(m['id'] as String); }))).toList()));
  }
}