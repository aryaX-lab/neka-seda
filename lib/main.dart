import 'dart:async';
import 'package:audio_service/audio_service.dart';
import 'package:audio_session/audio_session.dart';
import 'package:dynamic_color/dynamic_color.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';
import 'providers/core.dart';
import 'screens/library_screens.dart';
import 'screens/player_screens.dart';
import 'screens/splash_screen.dart';
import 'screens/utility_screens.dart';
import 'services/core.dart';
import 'services/hive_init.dart';
import 'theme/app_theme.dart';

final Completer<NekaSedaAudioHandler> bootCompleter =
    Completer<NekaSedaAudioHandler>();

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
  await CacheManager.instance.init();

  try {
    final session = await AudioSession.instance;
    await session.configure(const AudioSessionConfiguration.music());
  } catch (_) {}

  // 1) اسپلش را فوری نشان بده (هرگز ANR نمی‌دهد)
  runApp(const NekaBootstrap());

  // 2) سرویس صدا را با timeout در پس‌زمینه بساز
  NekaSedaAudioHandler handler;
  try {
    handler = await AudioService.init(
      builder: () => NekaSedaAudioHandler(),
      config: const AudioServiceConfig(
        androidNotificationChannelId: 'com.melika.nekaseda.audio',
        androidNotificationChannelName: 'پخش نکا صدا',
        androidNotificationOngoing: false,
        androidStopForegroundOnPause: true,
      ),
    ).timeout(const Duration(seconds: 10));
  } catch (_) {
    handler = NekaSedaAudioHandler();
  }
  if (!bootCompleter.isCompleted) bootCompleter.complete(handler);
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
        ChangeNotifierProvider(
          create: (ctx) =>
              PlayerProvider()..attach(handler, ctx.read<LibraryProvider>()),
        ),
      ],
      child: Consumer<SettingsProvider>(builder: (context, st, _) {
        return DynamicColorBuilder(builder: (lightDyn, darkDyn) {
          final useDyn = st.dynamicColor;
          final light = useDyn && lightDyn != null
              ? lightDyn.harmonized()
              : AppTheme.fallback(Brightness.light);
          final dark = useDyn && darkDyn != null
              ? darkDyn.harmonized()
              : AppTheme.fallback(Brightness.dark);
          return MaterialApp(
            title: 'نکا صدا',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.build(light),
            darkTheme: AppTheme.build(dark, amoled: st.isAmoled),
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
              '/artist_details': (ctx) => ArtistDetailsScreen(
                  artistId:
                      (ModalRoute.of(ctx)?.settings.arguments as String?) ?? ''),
              '/genre': (ctx) => GenreScreen(
                  genreKey:
                      (ModalRoute.of(ctx)?.settings.arguments as String?) ?? ''),
              '/library': (_) => const LibraryScreen(),
              '/search': (_) => const SearchScreen(),
              '/now_playing': (_) => const NowPlayingScreen(),
              '/queue': (_) => const QueueScreen(),
              '/downloads': (_) => const DownloadsScreen(),
              '/stats': (_) => const StatsScreen(),
              '/notifications': (_) => const NotificationsScreen(),
              '/settings': (_) => const SettingsScreen(),
              '/driving': (_) => const DrivingModeScreen(),
              '/about': (_) => const AboutScreen(),
              '/playlist': (ctx) => PlaylistSongsScreen(
                  playlistId:
                      (ModalRoute.of(ctx)?.settings.arguments as String?) ?? ''),
            },
          );
        });
      }),
    );
  }
}