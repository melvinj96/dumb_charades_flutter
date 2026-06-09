/// Analytics facade. Logs to debug in dev; wire Firebase when configured.
class AnalyticsService {
  static AnalyticsService? _instance;
  static AnalyticsService get instance => _instance ??= AnalyticsService._();

  AnalyticsService._();

  String? _sessionId;

  void startSession() {
    _sessionId = DateTime.now().millisecondsSinceEpoch.toString();
    logEvent('app_opened');
  }

  void logEvent(String name, [Map<String, Object?>? params]) {
    final props = <String, Object?>{
      if (_sessionId != null) 'session_id': _sessionId,
      ...?params,
    };
    assert(() {
      // ignore: avoid_print
      print('[Analytics] $name $props');
      return true;
    }());
  }

  void logMovieGenerated({
    required String movieId,
    required List<String> languages,
    List<String>? decades,
    List<String>? difficulties,
    required int timerSeconds,
    String? gameMode,
    bool hasPoster = false,
  }) {
    logEvent('movie_generated', {
      'movie_id': movieId,
      'language_or_category': languages.join(','),
      'decade': decades?.join(',') ?? 'all',
      'difficulty': difficulties?.join(',') ?? 'all',
      'timer_duration': timerSeconds,
      if (gameMode != null) 'game_mode': gameMode,
      'has_poster': hasPoster,
    });
  }

  void logRoundCompleted({required String movieId, required bool endedByTimer}) {
    logEvent('round_completed', {
      'movie_id': movieId,
      'ended_by_timer': endedByTimer,
    });
  }
}
