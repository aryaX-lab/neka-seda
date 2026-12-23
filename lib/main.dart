import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'package:audio_service/audio_service.dart';
import 'package:audio_session/audio_session.dart';
import 'core/theme/app_theme.dart';
import 'services/hive_init.dart';
import 'services/audio_handler.dart';
import 'providers/catalog_provider.dart';
import 'providers/player_provider.dart';
import 'providers/library_provider.dart';
import 'providers/settings_provider.dart';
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

Future<void> main() async{
  WidgetsFlutterBinding.ensureInitialized();
  await HiveInit.init();
  final session=await AudioSession.instance;
  await session.configure(const AudioSessionConfiguration.music());
  final handler=await AudioService.init(builder:()=>NekaAudioHandler(),config:const AudioServiceConfig(androidNotificationChannelId:'com.example.neka_seda.audio',androidNotificationChannelName:'Neka Seda',androidNotificationOngoing:true,androidStopForegroundOnPause:true));
  final settings=SettingsProvider();
  runApp(MultiProvider(providers:[
    ChangeNotifierProvider(create:(_)=>CatalogProvider()..load()),
    ChangeNotifierProvider(create:(_)=>settings),
    ChangeNotifierProvider(create:(_)=>LibraryProvider()),
    ChangeNotifierProvider(create:(_)=>PlayerProvider(handler,settings)),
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
      '/now_playing':(_)=>const PlayerScreen(),
      '/queue':(_)=>const QueueScreen(),
      '/equalizer':(_)=>const EqualizerScreen(),
      '/wrapped':(_)=>const WrappedScreen(),
      '/driving':(_)=>const DrivingScreen(),
      '/settings':(_)=>const SettingsScreen(),
      '/about':(_)=>const AboutScreen(),
      '/notifications':(_)=>const NotificationsScreen(),
      '/favorites':(_)=>const AppShell(),
    },
    onGenerateRoute:(s){
      if(s.name=='/artist')return MaterialPageRoute(builder:(_)=>ArtistScreen(artistId:s.arguments as String));
      if(s.name=='/genre')return MaterialPageRoute(builder:(_)=>GenreScreen(genre:s.arguments as String));
      if(s.name=='/playlist')return MaterialPageRoute(builder:(_)=>PlaylistScreen(playlistId:s.arguments as String));
      return null;
    },
  );
}