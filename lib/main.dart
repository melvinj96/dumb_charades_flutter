import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app/router.dart';
import 'app/theme.dart';
import 'services/ad_service.dart';
import 'services/analytics_service.dart';
import 'services/audio_setup.dart';
import 'services/movie_service.dart';
import 'services/music_service.dart';
import 'services/premium_service.dart';
import 'services/settings_service.dart';
import 'services/sfx_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Use bundled Bangers font only — no runtime font downloads.
  GoogleFonts.config.allowRuntimeFetching = false;

  await Future.wait([
    SettingsService.init(),
    AudioSetup.configureGlobal(),
    SfxService.init(),
    MusicService.init(),
    MovieService.loadMovies(),
  ]);

  AnalyticsService.instance.startSession();
  runApp(const DumbCharadesApp());

  // Monetization SDKs can initialize after the first frame.
  WidgetsBinding.instance.addPostFrameCallback((_) {
    _initMonetization();
  });
}

Future<void> _initMonetization() async {
  await PremiumService.instance.initialize();
  await AdService.instance.initialize();
}

class DumbCharadesApp extends StatefulWidget {
  const DumbCharadesApp({super.key});

  @override
  State<DumbCharadesApp> createState() => _DumbCharadesAppState();
}

class _DumbCharadesAppState extends State<DumbCharadesApp>
    with WidgetsBindingObserver {
  late final GoRouter _router = createRouter();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _router.routerDelegate.addListener(_onRouteChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      MusicService.playIfAllowed();
    });
  }

  @override
  void dispose() {
    _router.routerDelegate.removeListener(_onRouteChanged);
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  void _onRouteChanged() {
    MusicService.playIfAllowed();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final inForeground = state == AppLifecycleState.resumed;
    MusicService.onAppLifecycleChanged(inForeground);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Dum Dum Charades',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.build(),
      routerConfig: _router,
    );
  }
}
