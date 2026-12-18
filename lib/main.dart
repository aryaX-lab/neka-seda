import 'package:audio_service/audio_service.dart';
import 'package:audio_session/audio_session.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'providers/catalog_provider.dart';
import 'providers/library_provider.dart';
import 'providers/player_provider.dart';
import 'providers/settings_provider.dart';
import 'screens/artist_details_screen.dart';
import 'screens/artists_screen.dart';
import 'screens/driving_mode_screen.dart';
import 'screens/genre_screen.dart';
import 'screens/home_screen.dart';
import 'screens/library_screen.dart';
import 'screens/now_playing_screen.dart';
import 'screens/search_screen.dart';
import 'screens/settings_screen.dart';
import 'services/audio_handler.dart';
import 'services/cache_manager.dart';
import 'services/hive_init.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await HiveInit.init();
  await CacheManager.instance.init();
  final session = await AudioSession.instance;
  await session.configure(const AudioSessionConfiguration.music());
  final handler = await AudioService.init(
    builder: () => NekaSedaAudioHandler(),
    config: const AudioServiceConfig(
      androidNotificationChannelId: 'com.melika.nekaseda.audio',
      androidNotificationChannelName: 'پخش نکا صدا',
      androidNotificationOngoing: true,
      androidStopForegroundOnPause: true,
    ),
  );
  runApp(NekaSedaApp(handler: handler));
}

class NekaSedaApp extends StatelessWidget {
  final NekaSedaAudioHandler handler;
  const NekaSedaApp({super.key, required this.handler});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => SettingsProvider()),
        ChangeNotifierProvider(create: (_) => LibraryProvider()),
        ChangeNotifierProvider(create: (_) => CatalogProvider()),
        ChangeNotifierProvider(
          create: (ctx) =>
              PlayerProvider()..attach(handler, ctx.read<LibraryProvider>()),
        ),
      ],
      child: Consumer<SettingsProvider>(
        builder: (context, settings, _) {
          return MaterialApp(
            title: 'نکا صدا',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            darkTheme:
                settings.isAmoled ? AppTheme.amoledTheme : AppTheme.darkTheme,
            themeMode: settings.themeMode,
            locale: const Locale('fa', 'IR'),
            supportedLocales: const [Locale('fa', 'IR')],
            localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            initialRoute: '/',
            routes: {
              '/': (_) => const HomeScreen(),
              '/artists': (_) => const ArtistsScreen(),
              '/artist_details': (ctx) => ArtistDetailsScreen(
                  artistId:
                      (ModalRoute.of(ctx)?.settings.arguments as String?) ?? ''),
              '/genre': (ctx) => GenreScreen(
                  genreKey:
                      (ModalRoute.of(ctx)?.settings.arguments as String?) ?? ''),
              '/library': (_) => const LibraryScreen(),
              '/search': (_) => const SearchScreen(),
              '/now_playing': (_) => const NowPlayingScreen(),
              '/settings': (_) => const SettingsScreen(),
              '/driving': (_) => const DrivingModeScreen(),
            },
          );
        },
      ),
    );
  }
}