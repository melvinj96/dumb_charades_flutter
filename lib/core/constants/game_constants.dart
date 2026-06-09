import 'package:flutter/material.dart';

/// Game filter and timer options aligned with the PRD.
class GameConstants {
  GameConstants._();

  static const String appName = 'Dum Dum Charades';
  static const String companyName = 'enjoy games';

  static const List<String> languages = [
    'English',
    'Hindi',
    'Tamil',
    'Telugu',
    'Malayalam',
    'Disney/Kids',
  ];

  static const List<String> decades = [
    '1980s',
    '1990s',
    '2000s',
    '2010s',
    '2020s',
  ];

  static const List<String> difficulties = [
    'Easy',
    'Medium',
    'Hard',
  ];

  /// PRD timer presets: seconds and label.
  static const List<({int seconds, String label})> timerPresets = [
    (seconds: 0, label: 'No Time Limit'),
    (seconds: 30, label: '30 seconds'),
    (seconds: 60, label: '1 minute'),
    (seconds: 120, label: '2 minutes'),
    (seconds: 180, label: '3 minutes'),
    (seconds: 300, label: '5 minutes'),
    (seconds: 600, label: '10 minutes'),
  ];

  static const int defaultTimerSeconds = 120;

  /// Skip limit: [skipLimitUnlimited] = no cap; otherwise 0–[maxSkipLimit].
  static const int skipLimitUnlimited = -1;
  static const int minSkipLimit = 0;
  static const int maxSkipLimit = 10;
  static const int defaultSkipLimit = skipLimitUnlimited;
  static const String fallbackPosterAsset = 'assets/enjoy_game_cover.jpg';
  static const String homeBackgroundAsset = 'assets/images/home_background.png';
  static const String setupBackgroundAsset = 'assets/images/base_background.png';

  static const String noMoviesMessage =
      'No movies found for this combination. Try changing the language or decade.';

  static const int minTeams = 1;
  static const int maxTeams = 5;
  static const int defaultTeamCount = 2;

  static String defaultTeamName(int index) => 'Team ${index + 1}';

  static List<String> defaultTeamNames(int count) =>
      List.generate(count, defaultTeamName);

  /// Distinct colors for team badges and scoreboard chips.
  static const List<Color> teamColors = [
    Color(0xFFDC2626),
    Color(0xFF2563EB),
    Color(0xFF16A34A),
    Color(0xFF9333EA),
    Color(0xFFEA580C),
  ];
}
