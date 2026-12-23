import 'package:flutter/material.dart';
import '../features/home/home_screen.dart'; import '../features/library/library_screen.dart'; import '../features/search/search_screen.dart'; import '../features/downloads/downloads_screen.dart'; import '../features/stats/stats_screen.dart'; import 'mini_player.dart'; import '../core/utils/haptics.dart'; import '../core/icons/app_icons.dart';
class AppShell extends StatefulWidget { final int initial; const AppShell({super.key,this.initial=0}); @override State<AppShell> createState()=>_AppShellState(); }
class _AppShellState extends State<AppShell> {
  late int _i=widget.initial;
  static const _labels=['خانه','کتابخانه','جستجو','دانلودها','آمار'];
  static const _icons=['home','library','search','download','stats'];
  @override Widget build(BuildContext context)=>Scaffold(
    body:IndexedStack(index:_i,children:[HomeScreen(),LibraryScreen(),SearchScreen(),DownloadsScreen(),StatsScreen()]),
    bottomNavigationBar:Column(mainAxisSize:MainAxisSize.min,children:[const MiniPlayer(),NavigationBar(selectedIndex:_i,onDestinationSelected:(x){ Haptics.selection(); setState(()=>_i=x); },destinations:_labels.asMap().entries.map((e)=>NavigationDestination(icon:AppIcon(_icons[e.key],size:22,color:Colors.white70),label:e.value)).toList())]),
  );
}