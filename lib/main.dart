import 'dart:async';
import 'package:audio_service/audio_service.dart';
import 'package:audio_session/audio_session.dart';
import 'package:dynamic_color/dynamic_color.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';
import 'providers/core.dart';
import 'screens/library_screens.dart';
import 'screens/player_screens.dart';
import 'screens/stats_screen.dart';
import 'screens/library_pro.dart';
import 'screens/equalizer_screen.dart';
import 'screens/wrapped_screen.dart';
import 'features/splash/splash_screen.dart';
import 'screens/utility_screens.dart';
import 'services/core.dart';
import 'services/hive_init.dart';
import 'theme/app_theme.dart';

final Completer<NekaSedaAudioHandler> bootCompleter = Completer<NekaSedaAudioHandler>();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
    await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    systemNavigationBarColor: Colors.transparent,
    statusBarColor: Colors.transparent,
  ));

  await Hive.initFlutter();
  await HiveInit.init();
  await Hive.openBox('stats');
  await Hive.openBox('notif');
  await Hive.openBox('search_hist');
  await Hive.openBox('stats_daily');
  await CacheManager.instance.init();

  try {
    await Permission.notification.request();
  } catch (_) {}

  try {
    final session = await AudioSession.instance;
    await session.configure(const AudioSessionConfiguration.music());
  } catch (_) {}

  runApp(const NekaBootstrap());

  final initFuture = _initAudio();
  await Future<void>.delayed(const Duration(seconds: 10)); // اسپلش ۱۰ ثانیه
  final handler = await initFuture;
  if (!bootCompleter.isCompleted) bootCompleter.complete(handler);
}

Future<NekaSedaAudioHandler> _initAudio() async {
  try {
    return await AudioService.init(
      builder: () => NekaSedaAudioHandler(),
      config: const AudioServiceConfig(
        androidNotificationChannelId: 'com.melika.nekaseda.audio',
        androidNotificationChannelName: 'پخش نکا صدا',
        androidNotificationOngoing: false,
        androidStopForegroundOnPause: true,
      ),
    ).timeout(const Duration(seconds: 9));
  } catch (_) {
    return NekaSedaAudioHandler();
  }
}

class NekaBootstrap extends StatelessWidget {
  const NekaBootstrap({super.key});
  @override
  Widget build(BuildContext context) {
    return FutureBuilder<NekaSedaAudioHandler>(
      future: bootCompleter.future,
      builder: (context, snap) {
        if (!snap.hasData) return const SplashScreen();
        return NekaSedaApp(handler: snap.data!);
      },
    );
  }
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
        ChangeNotifierProvider(create: (ctx) => PlayerProvider()..attach(handler, ctx.read<LibraryProvider>())),
      ],
      child: Consumer<SettingsProvider>(builder: (context, st, _) {
        return DynamicColorBuilder(builder: (lightDyn, darkDyn) {
          return MaterialApp(home: const SplashScreen(), 
            title: 'نکا صدا',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.build(AppTheme.fallback(Brightness.light)),
            darkTheme: AppTheme.build(AppTheme.fallback(Brightness.dark), amoled: st.isAmoled),
            themeMode: st.themeModeName == 'light'
                ? ThemeMode.light
                : st.themeModeName == 'system'
                    ? ThemeMode.system
                    : ThemeMode.dark,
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
              '/artist_details': (ctx) => ArtistDetailsScreen(artistId: (ModalRoute.of(ctx)?.settings.arguments as String?) ?? ''),
              '/genre': (ctx) => GenreScreen(genreKey: (ModalRoute.of(ctx)?.settings.arguments as String?) ?? ''),
              '/library': (_) => const LibraryProScreen(),
              '/search': (_) => const SearchScreen(),
              '/now_playing': (_) => const NowPlayingScreen(),
              '/queue': (_) => const QueueScreen(),
              '/downloads': (_) => const DownloadsScreen(),
              '/stats': (_) => const StatsProScreen(),
      '/equalizer': (_) => const EqualizerScreen(),
      '/wrapped': (_) => const WrappedScreen(),
              '/notifications': (_) => const NotificationsScreen(),
              '/settings': (_) => const SettingsScreen(),
              '/driving': (_) => const DrivingModeScreen(),
              '/about': (_) => const AboutScreen(),
              '/playlist': (ctx) => PlaylistManageScreen(playlistId: (ModalRoute.of(ctx)?.settings.arguments as String?) ?? ''),
            },
          );
        });
      }),
    );
  }
}