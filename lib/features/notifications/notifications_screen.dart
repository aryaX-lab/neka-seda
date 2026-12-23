import 'package:flutter/material.dart';
import '../../services/notifications.dart'; import '../../widgets/empty_state.dart';
class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});
  @override Widget build(BuildContext context){
    final l=Notify.list();
    return Scaffold(appBar:AppBar(title:const Text('مرکز اعلان‌ها'),actions:[IconButton(icon:const Icon(Icons.delete_sweep_rounded),onPressed:(){ Notify.clear(); Navigator.pushReplacementNamed(context,'/notifications'); })]),
    body:l.isEmpty?const EmptyState(icon:Icons.notifications_off_rounded,text:'اعلانی نیست.'):ListView(children:l.map((m)=>ListTile(leading:Icon(m['type']=='error'?Icons.error_rounded:Icons.check_circle_rounded,color:m['type']=='error'?Colors.red:Colors.green),title:Text(m['title'] as String),subtitle:Text(m['body'] as String))).toList()));
  }
}