import 'package:flutter/material.dart'; import 'package:provider/provider.dart';
import '../../providers/catalog_provider.dart'; import '../../widgets/song_tile.dart'; import '../../widgets/empty_state.dart';
class SearchScreen extends StatefulWidget { const SearchScreen({super.key}); @override State<SearchScreen> createState()=>_SearchScreenState(); }
class _SearchScreenState extends State<SearchScreen> {
  String _q='';
  @override Widget build(BuildContext context){
    final cat=context.watch<CatalogProvider>(); final res=cat.search(_q);
    return Scaffold(appBar:AppBar(title:const Text('جستجو')),body:Column(children:[
      Padding(padding:const EdgeInsets.all(16),child:TextField(onChanged:(v)=>setState(()=>_q=v),decoration:const InputDecoration(hintText:'جستجوی آهنگ یا هنرمند...',prefixIcon:Icon(Icons.search_rounded)))),
      Expanded(child:_q.isEmpty?const EmptyState(icon:Icons.search_rounded,text:'برای جستجو تایپ کنید...'):res.isEmpty?const EmptyState(icon:Icons.search_off_rounded,text:'نتیجه‌ای یافت نشد.'):ListView(children:res.map((s)=>SongTile(song:s)).toList())),
    ]));
  }
}