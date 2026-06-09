import '../core/constants/game_constants.dart';
import 'game_mode.dart';
import 'movie.dart';

class GameSettings {
  final GameMode gameMode;
  final List<String> teamNames;
  final List<String> selectedLanguages;
  final List<String> selectedDecades;
  final List<String> selectedDifficulties;
  final int timerSeconds;
  /// Max skips per turn: [GameConstants.skipLimitUnlimited] = unlimited; else 0–10.
  final int skipLimit;
  final Movie? movie;

  const GameSettings({
    required this.gameMode,
    required this.teamNames,
    required this.selectedLanguages,
    required this.selectedDecades,
    required this.selectedDifficulties,
    required this.timerSeconds,
    this.skipLimit = GameConstants.defaultSkipLimit,
    this.movie,
  });

  int get teamCount => teamNames.length;

  GameSettings copyWith({
    GameMode? gameMode,
    List<String>? teamNames,
    List<String>? selectedLanguages,
    List<String>? selectedDecades,
    List<String>? selectedDifficulties,
    int? timerSeconds,
    int? skipLimit,
    Movie? movie,
    bool clearMovie = false,
  }) {
    return GameSettings(
      gameMode: gameMode ?? this.gameMode,
      teamNames: teamNames ?? this.teamNames,
      selectedLanguages: selectedLanguages ?? this.selectedLanguages,
      selectedDecades: selectedDecades ?? this.selectedDecades,
      selectedDifficulties: selectedDifficulties ?? this.selectedDifficulties,
      timerSeconds: timerSeconds ?? this.timerSeconds,
      skipLimit: skipLimit ?? this.skipLimit,
      movie: clearMovie ? null : (movie ?? this.movie),
    );
  }

  /// Default settings for a fresh game session.
  factory GameSettings.defaults({
    GameMode gameMode = GameMode.oneVsOne,
    int timerSeconds = GameConstants.defaultTimerSeconds,
  }) {
    return GameSettings(
      gameMode: gameMode,
      teamNames: GameConstants.defaultTeamNames(GameConstants.defaultTeamCount),
      selectedLanguages: const [],
      selectedDecades: const [],
      selectedDifficulties: const [],
      timerSeconds: timerSeconds,
      skipLimit: GameConstants.defaultSkipLimit,
    );
  }

  bool get hasUnlimitedSkips => skipLimit == GameConstants.skipLimitUnlimited;

  String get skipLimitLabel {
    if (hasUnlimitedSkips) return 'Unlimited';
    if (skipLimit == 0) return 'No skips';
    if (skipLimit == 1) return '1 skip';
    return '$skipLimit skips';
  }

  String get timerLabel {
    if (timerSeconds == 0) return 'No Time Limit';
    if (timerSeconds < 60) return '$timerSeconds sec';
    final mins = timerSeconds ~/ 60;
    final secs = timerSeconds % 60;
    if (secs == 0) return '$mins min';
    return '$mins min $secs sec';
  }
}
