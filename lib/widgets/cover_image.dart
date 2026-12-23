import 'package:flutter/material.dart'; import 'package:cached_network_image/cached_network_image.dart'; import '../core/theme/app_theme.dart';
class CoverImage extends StatelessWidget {
  final String url; final double size; final double radius;
  const CoverImage({super.key,required this.url,this.size=56,this.radius=14});
  @override
  Widget build(BuildContext context)=>ClipRRect(borderRadius:BorderRadius.circular(radius),child:CachedNetworkImage(imageUrl:url,width:size,height:size,fit:BoxFit.cover,placeholder:(c,u)=>Container(width:size,height:size,color:AppTheme.card),errorWidget:(c,u,e)=>Container(width:size,height:size,color:AppTheme.card,child:const Icon(Icons.music_note_rounded,color:AppTheme.amberVivid))));
}