import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'core/theme/app_theme.dart';
import 'services/hive_init.dart';
import 'services/background_sync.dart';
import 'services/audio_handler.dart';
import 'services/cache_manager.dart';
import 'services/stats_service.dart';
import 'services/notifications.dart';
import 'providers/catalog_provider.dart';
import 'providers/player_provider.dart';
import 'providers/library_provider.dart';
import 'providers/settings_provider.dart';
import 'providers/search_provider.dart';
import 'features/splash/splash_screen.dart';
import 'widgets/app_shell.dart';
import 'features/player/player_screen.dart';
import 'features/player/queue_screen.dart';
import 'features/equalizer/equalizer_screen.dart';
import 'features/wrapped/wrapped_screen.dart';
import 'features/driving/driving_screen.dart';
import 'features/settings/settings_screen.dart';
import 'features/settings/about_screen.dart';
import 'features/notifications/notifications_screen.dart';
import 'features/library/artist_screen.dart';
import 'features/library/genre_screen.dart';
import 'features/library/playlist_screen.dart';
import 'features/player/mazandaran_mode.dart';

Future<void> main() async{
  WidgetsFlutterBinding.ensureInitialized();
  try{ await HiveInit.init(); await BackgroundSync.init(); }catch(e){ /* optional */ }
  final handler=NekaAudioHandler();
  final settings=SettingsProvider();
  runApp(MultiProvider(providers:[
    ChangeNotifierProvider(create:(_)=>CatalogProvider()..load()),
    ChangeNotifierProvider(create:(_)=>settings),
    ChangeNotifierProvider(create:(_)=>LibraryProvider()),
    ChangeNotifierProvider(create:(_)=>SearchProvider()),
    ChangeNotifierProvider(create:(_)=>PlayerProvider(handler,settings)),
    ChangeNotifierProvider.value(value:CacheManager.instance),
    ChangeNotifierProvider.value(value:StatsService.instance),
    ChangeNotifierProvider.value(value:Notify.instance),
  ],child:const NekaApp()));
}
class NekaApp extends StatelessWidget {
  const NekaApp({super.key});
  @override Widget build(BuildContext context)=>MaterialApp(
    title:'نکا صدا',debugShowCheckedModeBanner:false,
    locale:const Locale('fa','IR'),supportedLocales:const [Locale('fa','IR'),Locale('en')],
    localizationsDelegates:const [GlobalMaterialLocalizations.delegate,GlobalWidgetsLocalizations.delegate,GlobalCupertinoLocalizations.delegate],
    theme:AppTheme.build(AppTheme.fallback(Brightness.light)),
    darkTheme:AppTheme.build(AppTheme.fallback(Brightness.dark),amoled:context.watch<SettingsProvider>().amoled),
    themeMode:context.watch<SettingsProvider>().themeMode,
    home:const SplashScreen(),
    routes:{
      '/shell':(_)=>const AppShell(),
      '/shell_fav':(_)=>const AppShell(initial:1),
      '/shell_dl':(_)=>const AppShell(initial:3),
      '/shell_stats':(_)=>const AppShell(initial:4),
      '/now_playing':(_)=>const PlayerScreen(),
      '/queue':(_)=>const QueueScreen(),
      '/equalizer':(_)=>const EqualizerScreen(),
      '/wrapped':(_)=>const WrappedScreen(),
      '/driving':(_)=>const DrivingScreen(),
      '/settings':(_)=>const SettingsScreen(),
      '/about':(_)=>const AboutScreen(),
      '/notifications':(_)=>const NotificationsScreen(),
      '/mazandaran':(_)=>const MazandaranMode(),
      '/favorites':(_)=>const AppShell(initial:1),
    },
    onGenerateRoute:(s){
      if(s.name=='/artist'){return MaterialPageRoute(builder:(_)=>ArtistScreen(artistId:s.arguments as String));}
      if(s.name=='/genre'){return MaterialPageRoute(builder:(_)=>GenreScreen(genre:s.arguments as String));}
      if(s.name=='/playlist'){return MaterialPageRoute(builder:(_)=>PlaylistScreen(playlistId:s.arguments as String));}
      return null;
    },
  );
}