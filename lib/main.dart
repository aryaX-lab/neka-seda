import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'package:audio_service/audio_service.dart';
import 'services/hive_init.dart';
import 'services/audio_handler.dart';
import 'providers/settings_provider.dart';
import 'providers/artist_provider.dart';
import 'providers/playlist_provider.dart';
import 'providers/library_provider.dart';
import 'providers/player_provider.dart';
import 'theme/app_theme.dart';
import 'screens/home_screen.dart';
import 'screens/artists_screen.dart';
import 'screens/artist_details_screen.dart';
import 'screens/genre_screen.dart';
import 'screens/driving_mode_screen.dart';
// Import other screens as needed (search, now_playing, settings, library)

late NekaSedaAudioHandler audioHandler;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await HiveInit.init();
  
  audioHandler = await AudioService.init(
    builder: () => NekaSedaAudioHandler(),
    config: const AudioServiceConfig(
      androidNotificationChannelId: 'com.melika.nekaseda.audio',
      androidNotificationChannelName: 'نکا صدا',
      androidNotificationOngoing: true,
    ),
  );

  runApp(const NekaSedaApp());
}

class NekaSedaApp extends StatelessWidget {
  const NekaSedaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => SettingsProvider()),
        ChangeNotifierProvider(create: (_) => ArtistProvider()),
        ChangeNotifierProvider(create: (_) => PlaylistProvider()),
        ChangeNotifierProvider(create: (_) => LibraryProvider()),
        ChangeNotifierProvider(create: (_) => PlayerProvider()),
      ],
      child: Consumer<SettingsProvider>(
        builder: (context, settings, child) {
          final player = context.read<PlayerProvider>();
          // Initialize player with handler and baseUrl once providers are ready
          WidgetsBinding.instance.addPostFrameCallback((_) {
            player.init(audioHandler, context.read<LibraryProvider>(), settings.baseUrl);
          });

          return MaterialApp(
            title: 'نکا صدا',
            debugShowCheckedModeBanner: false,
            theme: settings.isAmoled ? AppTheme.amoledTheme : AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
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
              '/': (context) => const HomeScreen(),
              '/artists': (context) => const ArtistsScreen(),
              '/genre': (context) => GenreScreen(genreKey: ModalRoute.of(context)!.settings.arguments as String),
              '/artist_details': (context) => ArtistDetailsScreen(artistId: ModalRoute.of(context)!.settings.arguments as String),
              '/driving': (context) => const DrivingModeScreen(),
              // Add '/search', '/now_playing', '/settings', '/library' routes here
            },
          );
        },
      ),
    );
  }
}