import 'package:flutter/material.dart';
import '../features/home/home_screen.dart'; import '../features/library/library_screen.dart'; import '../features/search/search_screen.dart'; import '../features/downloads/downloads_screen.dart'; import '../features/stats/stats_screen.dart'; import 'mini_player.dart'; import '../core/utils/haptics.dart';
class AppShell extends StatefulWidget { const AppShell({super.key}); @override State<AppShell> createState()=>_AppShellState(); }
class _AppShellState extends State<AppShell> {
  int _i=0;
  static const _labels=['خانه','کتابخانه','جستجو','دانلودها','آمار'];
  static const _icons=[Icons.home_rounded,Icons.library_music_rounded,Icons.search_rounded,Icons.download_rounded,Icons.insights_rounded];
  @override Widget build(BuildContext context)=>Scaffold(
    body:IndexedStack(index:_i,children:const [HomeScreen(),LibraryScreen(),SearchScreen(),DownloadsScreen(),StatsScreen()]),
    bottomNavigationBar:Column(mainAxisSize:MainAxisSize.min,children:[const MiniPlayer(),NavigationBar(selectedIndex:_i,onDestinationSelected:(x){ Haptics.selection(); setState(()=>_i=x); },destinations:_labels.asMap().entries.map((e)=>NavigationDestination(icon:Icon(_icons[e.key]),label:e.value)).toList())]),
  );
}