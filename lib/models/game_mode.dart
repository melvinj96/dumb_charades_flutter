/// Game mode per PRD: structured one-movie-per-turn vs marathon rolling round.
enum GameMode {
  /// One movie per team turn; timer must stop before NEXT movie.
  oneVsOne,

  /// Guess many movies during one timed turn; [GUESSED] loads next movie without stopping timer.
  rolling,
}

extension GameModeLabel on GameMode {
  /// Short lobby label shown on chips.
  String get lobbyLabel => switch (this) {
        GameMode.oneVsOne => 'Classic',
        GameMode.rolling => 'Rolling',
      };

  /// Analytics / debug value.
  String get analyticsValue => switch (this) {
        GameMode.oneVsOne => '1_vs_1',
        GameMode.rolling => 'rolling',
      };

  /// One-line explanation for setup screen.
  String get description => switch (this) {
        GameMode.oneVsOne =>
          'Each team guesses one movie per turn within the timer.',
        GameMode.rolling =>
          'Each team guesses as many movies as they can per turn before time runs out. Tap GUESSED after each correct answer — or SKIP if it is too hard.',
      };
}
