import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';
import '../core/icons/app_icons.dart';
class CoverImage extends StatelessWidget {
  final String url; final double size; final double radius;
  const CoverImage({super.key,required this.url,this.size=56,this.radius=14});
  @override
  Widget build(BuildContext context){
    Widget ph=Container(width:size,height:size,color:AppTheme.card,child:Center(child:AppIcon('music',size:size*.4,color:AppTheme.amberVivid)));
    if(url.isEmpty){return ClipRRect(borderRadius:BorderRadius.circular(radius),child:ph);}
    return ClipRRect(borderRadius:BorderRadius.circular(radius),child:Image.network(url,width:size,height:size,fit:BoxFit.cover,
      loadingBuilder:(c,w,p)=>p==null?w:ph,
      errorBuilder:(c,e,s)=>ph));
  }
}