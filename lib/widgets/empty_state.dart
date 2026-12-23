import 'package:flutter/material.dart'; import '../core/theme/app_theme.dart';
class EmptyState extends StatelessWidget {
  final IconData icon; final String text;
  const EmptyState({super.key,required this.icon,required this.text});
  @override
  Widget build(BuildContext context)=>Center(child:Column(mainAxisSize:MainAxisSize.min,children:[Icon(icon,size:64,color:AppTheme.amberVivid.withValues(alpha:.6)),const SizedBox(height:16),Text(text,style:const TextStyle(color:Colors.white70,fontSize:15))]));
}