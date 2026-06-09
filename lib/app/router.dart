import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../core/widgets/route_error_screen.dart';
import '../models/game_settings.dart';
import '../screens/home/home_page.dart';
import '../screens/howto/howto_screen.dart';
import '../screens/reveal/movie_reveal_screen.dart';
import '../screens/settings_screen.dart';
import '../screens/setup/setup_wizard_screen.dart';

final GlobalKey<NavigatorState> rootNavigatorKey = GlobalKey<NavigatorState>();

GoRouter createRouter() {
  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: '/home',
    routes: [
      GoRoute(
        path: '/home',
        builder: (context, state) => const HomePage(),
      ),
      GoRoute(
        path: '/setup',
        builder: (context, state) {
          final initial = state.extra;
          if (initial != null && initial is! GameSettings) {
            return const RouteErrorScreen(
              message: 'Invalid setup state. Please start a new game from Home.',
            );
          }
          return SetupWizardScreen(initialSettings: initial as GameSettings?);
        },
      ),
      GoRoute(
        path: '/movie-reveal',
        builder: (context, state) {
          final settings = state.extra;
          if (settings is! GameSettings) {
            return const RouteErrorScreen(
              message:
                  'No game settings found. Complete setup or start from Home.',
            );
          }
          return MovieRevealScreen(settings: settings);
        },
      ),
      GoRoute(
        path: '/howto',
        builder: (context, state) => const HowToScreen(),
      ),
      GoRoute(
        path: '/settings',
        builder: (context, state) => const SettingsScreen(),
      ),
    ],
  );
}
