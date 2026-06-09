import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/constants/game_constants.dart';
import '../../core/widgets/ad_scaffold.dart';
import '../../core/widgets/comic_dot_pattern.dart';
import '../../models/game_mode.dart';
import '../../models/game_settings.dart';
import '../../models/movie.dart';
import '../../services/ad_service.dart';
import '../../services/analytics_service.dart';
import '../../services/movie_service.dart';
import '../../services/settings_service.dart';
import '../../services/music_service.dart';
import '../../services/sfx_service.dart';
import '../../services/timer_controller.dart';
import '../setup/lobby_comic_icon_button.dart';
import 'game_finish_modal.dart';
import 'reveal_comic_action_button.dart';

class MovieRevealScreen extends StatefulWidget {
  const MovieRevealScreen({super.key, required this.settings});

  final GameSettings settings;

  @override
  State<MovieRevealScreen> createState() => _MovieRevealScreenState();
}

class _MovieRevealScreenState extends State<MovieRevealScreen>
    with TickerProviderStateMixin {
  Movie? _movie;
  bool _loading = true;
  String? _errorMessage;

  bool _timerStarted = false;
  late int _timeLeft;

  TimerController? _timerController;

  bool _rolling = false;

  /// Titles guessed in the active Rolling turn (for summary).
  final List<String> _rollingGuessedTitles = [];

  /// Movie IDs already used this Rolling turn (guessed or skipped) — excluded from rerolls.
  final Set<String> _rollingTurnExcludedIds = {};

  /// Skips used this team turn (pre-timer + in-timer).
  int _skipsUsed = 0;

  /// Movies skipped this turn; after the limit, only these titles are offered.
  final List<Movie> _skippedMovies = [];

  /// Loading next movie after skip / guessed (avoids full-screen spinner).
  bool _swappingRollingMovie = false;

  /// Index of the team whose turn it is (0-based).
  int _activeTeamIndex = 0;

  /// Correct guesses scored per team this session.
  late List<int> _teamScores;

  /// Whether the active 1 vs 1 turn was guessed correctly before ending.
  bool _oneVsOneGuessed = false;

  /// Movie title and clues stay hidden until the acting player taps START!
  bool _movieRevealed = false;

  /// Show the mode how-to modal once when the game screen first loads.
  bool _pendingModeGuide = true;

  bool _playedTimerHalf = false;
  int? _lastCountdownSecond;

  /// 3-2-1 overlay before revealing a hidden movie; null when inactive.
  int? _preStartCountdown;

  late AnimationController _clapperController;
  late Animation<double> _clapperScale;
  late AnimationController _shineController;
  late AnimationController _pulseController;
  late Animation<double> _pulseAnim;

  bool get _hasTimer => widget.settings.timerSeconds > 0;

  bool get _hasUnlimitedSkips => widget.settings.hasUnlimitedSkips;

  bool get _atSkipLimit =>
      !_hasUnlimitedSkips && _skipsUsed >= widget.settings.skipLimit;

  int? get _skipsRemaining {
    if (_hasUnlimitedSkips) return null;
    return (widget.settings.skipLimit - _skipsUsed)
        .clamp(0, widget.settings.skipLimit);
  }

  bool get _canSkip {
    if (widget.settings.skipLimit == 0) return false;
    if (_movie == null || _swappingRollingMovie) return false;
    if (_hasUnlimitedSkips || !_atSkipLimit) return true;
    return _skippedMovies.isNotEmpty;
  }

  Set<String> _skipExcludeIds({required bool includeCurrent}) {
    final ids = <String>{
      if (includeCurrent && _movie != null) _movie!.id,
      if (_timerStarted && _rolling) ..._rollingTurnExcludedIds,
    };
    return ids;
  }

  void _resetSkipState() {
    _skipsUsed = 0;
    _skippedMovies.clear();
  }

  void _resetTimerAudio() {
    _playedTimerHalf = false;
    _lastCountdownSecond = null;
  }

  void _handleTimerAudio(int left) {
    if (!_hasTimer) return;

    final half = (widget.settings.timerSeconds / 2).ceil();
    if (left == half && !_playedTimerHalf) {
      _playedTimerHalf = true;
      SfxService.playTimerHalf();
    }

    if (left <= 10 && left > 0 && _lastCountdownSecond != left) {
      _lastCountdownSecond = left;
      SfxService.playCountdownTick();
    }
  }

  String get _activeTeamName => widget.settings.teamNames[_activeTeamIndex];

  Color get _activeTeamColor =>
      GameConstants.teamColors[_activeTeamIndex % GameConstants.teamColors.length];

  void _advanceTeam() {
    setState(() {
      _activeTeamIndex = (_activeTeamIndex + 1) % widget.settings.teamNames.length;
    });
  }

  @override
  void initState() {
    super.initState();
    _rolling = widget.settings.gameMode == GameMode.rolling;
    _timeLeft = widget.settings.timerSeconds;
    _teamScores = List.filled(widget.settings.teamNames.length, 0);

    _clapperController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 4000),
    )..repeat();
    _clapperScale = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.2), weight: 25),
      TweenSequenceItem(tween: Tween(begin: 1.2, end: 1.0), weight: 25),
      TweenSequenceItem(tween: ConstantTween(1.0), weight: 50),
    ]).animate(_clapperController);

    _shineController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat(period: const Duration(seconds: 3));

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    )..repeat(reverse: true);
    _pulseAnim = Tween<double>(begin: 0.85, end: 1.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    AdService.instance.startGameSession();
    MovieService.resetSession();
    _loadMovie();
  }

  @override
  void dispose() {
    MusicService.setGameplayActive(false);
    _timerController?.dispose();
    _clapperController.dispose();
    _shineController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  Future<void> _loadMovie({String? excludeId}) async {
    setState(() {
      _loading = true;
      _errorMessage = null;
      _timerStarted = false;
      _movieRevealed = false;
      _preStartCountdown = null;
      _swappingRollingMovie = false;
      _rollingGuessedTitles.clear();
      _rollingTurnExcludedIds.clear();
      _resetSkipState();
      _timeLeft = widget.settings.timerSeconds;
    });
    _timerController?.stop();
    _timerController?.dispose();
    _timerController = null;
    _resetTimerAudio();
    MusicService.setGameplayActive(false);
    final movie = await MovieService.getRandomMovie(
      widget.settings.selectedLanguages,
      widget.settings.selectedDecades,
      widget.settings.selectedDifficulties,
      excludeId: excludeId,
    );

    if (!mounted) return;

    if (movie.isEmptyResult) {
      setState(() {
        _loading = false;
        _movie = null;
        _errorMessage = GameConstants.noMoviesMessage;
      });
      AnalyticsService.instance.logEvent('no_movie_found');
      return;
    }

    if (!mounted) return;

    AnalyticsService.instance.logMovieGenerated(
      movieId: movie.id,
      languages: widget.settings.selectedLanguages,
      decades: widget.settings.selectedDecades,
      difficulties: widget.settings.selectedDifficulties,
      timerSeconds: widget.settings.timerSeconds,
      gameMode: widget.settings.gameMode.analyticsValue,
      hasPoster: false,
    );

    setState(() {
      _movie = movie;
      _loading = false;
    });

    if (_pendingModeGuide) {
      _pendingModeGuide = false;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _showModeGuideModal();
      });
    }
  }

  List<String> get _modeGuideTips {
    if (_rolling) {
      return const [
        'Tap START! to reveal the movie and begin the timer.',
        'Tap GUESSED! after each correct answer to score and load the next movie.',
        'Use SKIP! if you are stuck, or STOP! to end your turn early.',
      ];
    }
    return const [
      'Tap START! to reveal the movie and begin the round.',
      'Tap SKIP! if you want a different movie during your turn.',
      'Tap GUESSED! when correct, or STOP! to end the turn early.',
    ];
  }

  void _showModeGuideModal() {
    AnalyticsService.instance.logEvent('mode_guide_viewed', {
      'game_mode': widget.settings.gameMode.analyticsValue,
    });
    final tips = _modeGuideTips;
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        return Dialog(
          insetPadding: const EdgeInsets.symmetric(horizontal: 20),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: const BorderSide(color: Colors.black, width: 8),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${widget.settings.gameMode.lobbyLabel.toUpperCase()} MODE',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.bangers(
                    fontSize: 32,
                    color: const Color(0xFF7C3AED),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'HOW TO PLAY',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.bangers(
                    fontSize: 24,
                    color: const Color(0xFFDC2626),
                  ),
                ),
                const SizedBox(height: 16),
                ...List.generate(tips.length, (i) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 28,
                          height: 28,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: const Color(0xFFFACC15),
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.black, width: 3),
                          ),
                          child: Text(
                            '${i + 1}',
                            style: GoogleFonts.bangers(fontSize: 16),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            tips[i],
                            style: GoogleFonts.bangers(
                              fontSize: 17,
                              height: 1.25,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }),
                const SizedBox(height: 8),
                RevealComicActionButton(
                  label: 'GOT IT!',
                  color: const Color(0xFF22C55E),
                  showShine: true,
                  shineController: _shineController,
                  onTap: () => Navigator.of(ctx).pop(),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _startTimer() {
    if (_movie == null || _timerStarted || _preStartCountdown != null) return;

    if (!_movieRevealed) {
      _runPreStartCountdown();
      return;
    }

    _commitStartTimer();
  }

  Future<void> _runPreStartCountdown() async {
    SfxService.playCountdown321();

    for (final n in [3, 2, 1]) {
      if (!mounted) return;
      setState(() => _preStartCountdown = n);
      await Future<void>.delayed(const Duration(seconds: 1));
    }

    if (!mounted) return;
    setState(() => _preStartCountdown = null);
    _commitStartTimer();
  }

  void _commitStartTimer() {
    if (_movie == null || _timerStarted) return;

    if (!_movieRevealed) {
      AnalyticsService.instance.logEvent('movie_revealed', {
        'movie_id': _movie!.id,
        'game_mode': widget.settings.gameMode.analyticsValue,
      });
    }

    AnalyticsService.instance.logEvent('timer_started', {
      'movie_id': _movie!.id,
      'game_mode': widget.settings.gameMode.analyticsValue,
    });

    if (_rolling) {
      _rollingGuessedTitles.clear();
      _rollingTurnExcludedIds.clear();
    } else {
      _oneVsOneGuessed = false;
    }

    setState(() {
      _movieRevealed = true;
      _timerStarted = true;
      _timeLeft = widget.settings.timerSeconds;
    });

    _resetTimerAudio();
    MusicService.setGameplayActive(true);

    if (!_hasTimer) return;

    _timerController = TimerController(
      totalSeconds: widget.settings.timerSeconds,
      onTick: (left) {
        if (mounted) setState(() => _timeLeft = left);
        _handleTimerAudio(left);
      },
      onComplete: () => _resetRound(endedByTimer: true),
    );
    _timerController!.start();
  }

  Future<void> _confirmStopGame() async {
    if (!_timerStarted) return;

    _timerController?.pause();

    final confirmed = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        return Dialog(
          insetPadding: const EdgeInsets.symmetric(horizontal: 20),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: const BorderSide(color: Colors.black, width: 8),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'STOP TURN?',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.bangers(
                    fontSize: 36,
                    color: const Color(0xFFDC2626),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Are you sure you want to end this turn? The timer is paused.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.bangers(
                    fontSize: 18,
                    height: 1.25,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 20),
                RevealComicActionButton(
                  label: 'YES, STOP!',
                  color: const Color(0xFFEF4444),
                  onTap: () => Navigator.of(ctx).pop(true),
                ),
                const SizedBox(height: 12),
                RevealComicActionButton(
                  label: 'KEEP PLAYING!',
                  color: const Color(0xFF22C55E),
                  showShine: true,
                  shineController: _shineController,
                  onTap: () => Navigator.of(ctx).pop(false),
                ),
              ],
            ),
          ),
        );
      },
    );

    if (!mounted) return;

    if (confirmed == true) {
      await _resetRound(endedByTimer: false);
    } else {
      _timerController?.resume();
    }
  }

  Future<void> _feedback() async {
    if (SettingsService.vibrationEnabled) {
      await HapticFeedback.heavyImpact();
    }
  }

  /// Buzzer-style haptics + optional SFX when the countdown reaches zero.
  Future<void> _timeUpFeedback() async {
    if (SettingsService.vibrationEnabled) {
      await HapticFeedback.heavyImpact();
      await Future<void>.delayed(const Duration(milliseconds: 80));
      await HapticFeedback.heavyImpact();
    }
    await SfxService.playTimeUp();
  }

  Future<void> _resetRound({required bool endedByTimer}) async {
    final turnWasActive = _timerStarted;
    final rollingTurnEnding =
        widget.settings.gameMode == GameMode.rolling && turnWasActive;
    final oneVsOneTurnEnding =
        widget.settings.gameMode == GameMode.oneVsOne && turnWasActive;

    _timerController?.stop();
    _timerController?.dispose();
    _timerController = null;
    if (endedByTimer) {
      await _timeUpFeedback();
    } else {
      await _feedback();
    }

    final movie = _movie;
    if (movie != null) {
      AnalyticsService.instance.logRoundCompleted(
        movieId: movie.id,
        endedByTimer: endedByTimer,
      );
    }

    var turnPoints = 0;
    if (rollingTurnEnding) {
      turnPoints = _rollingGuessedTitles.length;
      AnalyticsService.instance.logEvent('rolling_turn_completed', {
        'guessed_count': turnPoints,
        'ended_by_timer': endedByTimer,
        'team_name': _activeTeamName,
      });
    } else if (oneVsOneTurnEnding && _oneVsOneGuessed) {
      turnPoints = 1;
      AnalyticsService.instance.logEvent('one_vs_one_guessed', {
        'movie_id': movie?.id,
        'team_name': _activeTeamName,
      });
    }

    if (!mounted) return;
    setState(() {
      if (turnPoints > 0) {
        _teamScores[_activeTeamIndex] += turnPoints;
      }
      _timerStarted = false;
      _timeLeft = widget.settings.timerSeconds;
      _swappingRollingMovie = false;
      _oneVsOneGuessed = false;
      _resetSkipState();
      _resetTimerAudio();
    });
    MusicService.setGameplayActive(false);

    if ((rollingTurnEnding || oneVsOneTurnEnding) && mounted) {
      AdService.instance.recordTurnCompleted();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _showTurnSummary(
            turnPoints: turnPoints,
            isRolling: rollingTurnEnding,
          );
        }
      });
    }
  }

  Future<void> _recordGuessedOneVsOne() async {
    if (!_timerStarted || _rolling || _movie == null) return;
    SfxService.playDing();
    MovieService.markGuessed(_movie!.id);
    _oneVsOneGuessed = true;
    await _resetRound(endedByTimer: false);
  }

  Future<void> _applyNextMovie(Movie next) async {
    if (!mounted) return;

    AnalyticsService.instance.logMovieGenerated(
      movieId: next.id,
      languages: widget.settings.selectedLanguages,
      decades: widget.settings.selectedDecades,
      difficulties: widget.settings.selectedDifficulties,
      timerSeconds: widget.settings.timerSeconds,
      gameMode: widget.settings.gameMode.analyticsValue,
      hasPoster: false,
    );

    setState(() {
      _movie = next;
      _swappingRollingMovie = false;
    });
  }

  Future<void> _showNoMovieSnackBar() async {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          GameConstants.noMoviesMessage,
          style: GoogleFonts.bangers(fontSize: 16),
        ),
      ),
    );
  }

  Future<void> _performSkip({required bool duringTimer}) async {
    if (_movie == null || !_canSkip) return;
    if (duringTimer && !_timerStarted) return;

    SfxService.playSkip();

    final current = _movie!;
    final pickingFromPool = _atSkipLimit;

    setState(() => _swappingRollingMovie = true);

    if (!pickingFromPool) {
      _skipsUsed++;
      if (!_skippedMovies.any((m) => m.id == current.id)) {
        _skippedMovies.add(current);
      }
    }

    if (duringTimer) {
      if (_rolling) {
        _rollingTurnExcludedIds.add(current.id);
        AnalyticsService.instance.logEvent('rolling_movie_skipped', {
          'movie_id': current.id,
          'guessed_count': _rollingGuessedTitles.length,
          'skips_used': _skipsUsed,
          'from_skipped_pool': pickingFromPool,
        });
      } else {
        AnalyticsService.instance.logEvent('movie_regenerated', {
          'game_mode': widget.settings.gameMode.analyticsValue,
          'action': 'skip',
          'skips_used': _skipsUsed,
          'from_skipped_pool': pickingFromPool,
          'during_timer': true,
        });
      }
    } else {
      AnalyticsService.instance.logEvent('movie_regenerated', {
        'game_mode': widget.settings.gameMode.analyticsValue,
        'action': 'skip',
        'skips_used': _skipsUsed,
        'from_skipped_pool': pickingFromPool,
      });
    }

    Movie next;
    if (pickingFromPool) {
      final pooled = MovieService.pickNextInOrder(
        _skippedMovies,
        currentId: current.id,
      );
      if (pooled == null) {
        setState(() => _swappingRollingMovie = false);
        return;
      }
      next = pooled;
    } else {
      final picked = await MovieService.pickRandomMovie(
        languages: widget.settings.selectedLanguages,
        decades: widget.settings.selectedDecades,
        difficulties: widget.settings.selectedDifficulties,
        excludeIds: _skipExcludeIds(includeCurrent: true),
      );
      if (!mounted) return;
      if (picked == null) {
        setState(() => _swappingRollingMovie = false);
        await _showNoMovieSnackBar();
        if (duringTimer) {
          await _resetRound(endedByTimer: false);
        }
        return;
      }
      next = picked;
    }

    await _applyNextMovie(next);
  }

  Future<void> _advanceRollingToNextMovie({required bool markGuessed}) async {
    if (!_rolling || !_timerStarted || _movie == null || _swappingRollingMovie) {
      return;
    }

    final current = _movie!;

    if (markGuessed) {
      SfxService.playDing();
      MovieService.markGuessed(current.id);
      _rollingGuessedTitles.add(current.title);
      AnalyticsService.instance.logEvent('rolling_movie_guessed', {
        'movie_id': current.id,
        'guessed_count': _rollingGuessedTitles.length,
      });
    }

    _rollingTurnExcludedIds.add(current.id);

    setState(() => _swappingRollingMovie = true);

    final next = await MovieService.getRandomMovie(
      widget.settings.selectedLanguages,
      widget.settings.selectedDecades,
      widget.settings.selectedDifficulties,
      excludeIds: _rollingTurnExcludedIds,
    );

    if (!mounted) return;

    if (next.isEmptyResult) {
      setState(() => _swappingRollingMovie = false);
      await _showNoMovieSnackBar();
      await _resetRound(endedByTimer: false);
      return;
    }

    await _applyNextMovie(next);
  }

  Future<void> _recordGuessedRolling() => _advanceRollingToNextMovie(markGuessed: true);

  Future<void> _skipRollingMovie() => _performSkip(duringTimer: true);

  Future<void> _skipOneVsOneMovie() => _performSkip(duringTimer: true);

  Future<void> _nextMovie() => _performSkip(duringTimer: false);

  void _showTurnSummary({required int turnPoints, required bool isRolling}) {
    AnalyticsService.instance.logEvent('turn_summary_viewed', {
      'guessed_count': turnPoints,
      'team_name': _activeTeamName,
      'game_mode': widget.settings.gameMode.analyticsValue,
    });
    final titles = List<String>.from(_rollingGuessedTitles);
    final teamName = _activeTeamName;
    final teamScore = _teamScores[_activeTeamIndex];

    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        return Dialog(
          insetPadding: const EdgeInsets.symmetric(horizontal: 20),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: const BorderSide(color: Colors.black, width: 8),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'TURN OVER!',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.bangers(
                    fontSize: 36,
                    color: const Color(0xFFDC2626),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  "$teamName's Turn",
                  textAlign: TextAlign.center,
                  style: GoogleFonts.bangers(
                    fontSize: 24,
                    color: _activeTeamColor,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  isRolling
                      ? (titles.isEmpty
                          ? '0 MOVIES GUESSED'
                          : '${titles.length} MOVIES GUESSED')
                      : (turnPoints > 0 ? 'CORRECT GUESS!' : 'NO POINTS THIS TURN'),
                  style: GoogleFonts.bangers(fontSize: 22, color: Colors.black87),
                ),
                const SizedBox(height: 4),
                Text(
                  '$teamName: $teamScore pts',
                  style: GoogleFonts.bangers(fontSize: 20, color: Colors.black54),
                ),
                const SizedBox(height: 12),
                if (isRolling && titles.isNotEmpty)
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 260),
                    child: ListView.separated(
                      shrinkWrap: true,
                      itemCount: titles.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 8),
                      itemBuilder: (context, i) {
                        return Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                          decoration: BoxDecoration(
                            color: const Color(0xFFE9D5FF),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: Colors.black, width: 3),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${i + 1}. ',
                                style: GoogleFonts.bangers(fontSize: 18, color: Colors.black54),
                              ),
                              Expanded(
                                child: Text(
                                  titles[i],
                                  style: GoogleFonts.bangers(fontSize: 18),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  )
                else if (isRolling)
                  Text(
                    'Mark movies with GUESSED! during play to score this round.',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.bangers(fontSize: 17, height: 1.2),
                  ),
                const SizedBox(height: 20),
                RevealComicActionButton(
                  label: 'NEXT TURN!',
                  color: const Color(0xFF22C55E),
                  showShine: true,
                  shineController: _shineController,
                  onTap: () async {
                    Navigator.of(ctx).pop();
                    await AdService.instance.showInterstitialIfEligible();
                    if (!mounted) return;
                    _advanceTeam();
                    _loadMovie(excludeId: _movie?.id);
                  },
                ),
                const SizedBox(height: 12),
                RevealComicActionButton(
                  label: 'SCORES!',
                  color: const Color(0xFFFACC15),
                  onTap: _showScoreboardModal,
                ),
                const SizedBox(height: 12),
                RevealComicActionButton(
                  label: 'FINISH!',
                  color: const Color(0xFF9333EA),
                  showShine: true,
                  shineController: _shineController,
                  onTap: () {
                    Navigator.of(ctx).pop();
                    AnalyticsService.instance.logEvent('game_finished', {
                      'game_mode': widget.settings.gameMode.analyticsValue,
                      'team_count': widget.settings.teamNames.length,
                    });
                    showGameFinishModal(
                      context: context,
                      teamNames: widget.settings.teamNames,
                      scores: _teamScores,
                      shineController: _shineController,
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  String _formatTime(int seconds) {
    final m = seconds ~/ 60;
    final s = seconds % 60;
    return '$m:${s.toString().padLeft(2, '0')}';
  }

  Color _difficultyColor(String d) {
    switch (d.toLowerCase()) {
      case 'easy':
        return const Color(0xFF4ADE80);
      case 'medium':
        return const Color(0xFFFACC15);
      case 'hard':
        return const Color(0xFFEF4444);
      default:
        return const Color(0xFF9CA3AF);
    }
  }

  Color get _timerBg {
    if (!_timerStarted) return const Color(0xFFD1D5DB);
    if (!_hasTimer) return const Color(0xFF4ADE80);
    if (_timeLeft < 30) return const Color(0xFFEF4444);
    return const Color(0xFF4ADE80);
  }

  @override
  Widget build(BuildContext context) {
    return AdScaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF9333EA), Color(0xFFEC4899), Color(0xFFF97316)],
          ),
        ),
        child: Stack(
          children: [
            const Positioned.fill(child: ComicDotPattern()),
            SafeArea(
              child: _loading
                  ? const Center(
                      child: CircularProgressIndicator(color: Colors.white),
                    )
                  : _errorMessage != null
                      ? _buildError()
                      : _buildGame(),
            ),
            if (_preStartCountdown != null) _buildPreStartCountdownOverlay(),
            if (!_loading && _errorMessage == null)
              Positioned(
                bottom: 72,
                right: 40,
                child: IgnorePointer(
                  child: AnimatedBuilder(
                    animation: _clapperController,
                    builder: (context, _) => Transform.rotate(
                      angle: _clapperController.value * 2 * pi,
                      child: Transform.scale(
                        scale: _clapperScale.value,
                        child: Opacity(
                          opacity: 0.3,
                          child: const Text('🎬', style: TextStyle(fontSize: 40)),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildError() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.black, width: 6),
              boxShadow: const [BoxShadow(offset: Offset(6, 6), color: Colors.black)],
            ),
            child: Text(
              _errorMessage!,
              textAlign: TextAlign.center,
              style: GoogleFonts.bangers(fontSize: 20),
            ),
          ),
          const SizedBox(height: 24),
          RevealComicActionButton(
            label: 'CHANGE!',
            color: const Color(0xFF3B82F6),
            onTap: () => context.go('/setup', extra: widget.settings),
          ),
          const SizedBox(height: 12),
          RevealComicActionButton(
            label: 'HOME!',
            color: const Color(0xFF9333EA),
            onTap: () => context.go('/home'),
          ),
        ],
      ),
    );
  }

  Widget _buildGame() {
    final movie = _movie!;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 130),
      child: Column(
        children: [
          _buildTopBar(context),
          const SizedBox(height: 16),
          if (!_timerStarted) ...[
            _buildTeamTurnBanner(),
            const SizedBox(height: 12),
          ],
          _buildModeStrip(),
          if (_rolling && _timerStarted) ...[
            const SizedBox(height: 12),
            _buildRollingProgress(),
          ],
          const SizedBox(height: 24),
          _buildTitleHeroCard(movie),
          if (_movieRevealed) ...[
            const SizedBox(height: 24),
            _buildDetailsCard(movie),
          ],
          const SizedBox(height: 16),
          if (_timerStarted) _buildActNowBanner(),
        ],
      ),
    );
  }

  void _showScoreboardModal() {
    showDialog<void>(
      context: context,
      builder: (ctx) {
        return Dialog(
          insetPadding: const EdgeInsets.symmetric(horizontal: 20),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: const BorderSide(color: Colors.black, width: 8),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'SCOREBOARD',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.bangers(
                    fontSize: 36,
                    color: const Color(0xFFDC2626),
                  ),
                ),
                const SizedBox(height: 16),
                ...List.generate(widget.settings.teamNames.length, (i) {
                  final isActive = i == _activeTeamIndex && !_timerStarted;
                  final color = GameConstants.teamColors[i % GameConstants.teamColors.length];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      decoration: BoxDecoration(
                        color: isActive ? color.withValues(alpha: 0.15) : const Color(0xFFF3F4F6),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isActive ? color : Colors.black,
                          width: isActive ? 5 : 3,
                        ),
                        boxShadow: const [BoxShadow(offset: Offset(3, 3), color: Colors.black)],
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              color: color,
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.black, width: 3),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              '${i + 1}',
                              style: GoogleFonts.bangers(fontSize: 16, color: Colors.white),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              widget.settings.teamNames[i],
                              style: GoogleFonts.bangers(
                                fontSize: 22,
                                color: isActive ? color : Colors.black87,
                              ),
                            ),
                          ),
                          Text(
                            '${_teamScores[i]}',
                            style: GoogleFonts.bangers(
                              fontSize: 28,
                              color: isActive ? color : const Color(0xFF374151),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
                const SizedBox(height: 8),
                RevealComicActionButton(
                  label: 'CLOSE',
                  color: const Color(0xFF9CA3AF),
                  onTap: () => Navigator.of(ctx).pop(),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildTeamTurnBanner() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
      decoration: BoxDecoration(
        color: _activeTeamColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.black, width: 6),
        boxShadow: const [BoxShadow(offset: Offset(6, 6), color: Colors.black)],
      ),
      child: Column(
        children: [
          Text(
            "${_activeTeamName.toUpperCase()}'S TURN!",
            textAlign: TextAlign.center,
            style: GoogleFonts.bangers(
              fontSize: 32,
              color: Colors.white,
              shadows: const [
                Shadow(offset: Offset(3, 3), color: Colors.black),
              ],
            ),
          ),
          const SizedBox(height: 4),
          Text(
            _timerStarted
                ? 'ROUND IN PROGRESS!'
                : _movieRevealed
                    ? 'TAP START! TO BEGIN THE ROUND'
                    : 'TAP START! TO REVEAL THE MOVIE',
            style: GoogleFonts.bangers(
              fontSize: 16,
              color: Colors.white.withValues(alpha: 0.9),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildModeStrip() {
    return Row(
      children: [
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.black, width: 5),
              boxShadow: const [BoxShadow(offset: Offset(4, 4), color: Colors.black)],
            ),
            child: Text(
              '${widget.settings.gameMode.lobbyLabel.toUpperCase()} MODE',
              textAlign: TextAlign.center,
              style: GoogleFonts.bangers(
                fontSize: 20,
                color: const Color(0xFF7C3AED),
                shadows: const [Shadow(offset: Offset(2, 2), color: Color(0x22000000))],
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: _showScoreboardModal,
            borderRadius: BorderRadius.circular(12),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFFFACC15),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.black, width: 5),
                boxShadow: const [BoxShadow(offset: Offset(4, 4), color: Colors.black)],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.emoji_events, size: 22, color: Colors.black87),
                  const SizedBox(width: 6),
                  Text(
                    'SCORES',
                    style: GoogleFonts.bangers(
                      fontSize: 18,
                      color: Colors.black87,
                      shadows: const [Shadow(offset: Offset(1, 1), color: Color(0x33000000))],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRollingProgress() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      decoration: BoxDecoration(
        color: const Color(0xFFFDE047),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.black, width: 5),
        boxShadow: const [BoxShadow(offset: Offset(4, 4), color: Colors.black)],
      ),
      child: Text(
        '${_rollingGuessedTitles.length} GUESSED — KEEP GOING!',
        textAlign: TextAlign.center,
        style: GoogleFonts.bangers(
          fontSize: 20,
          color: Colors.black87,
          shadows: const [Shadow(offset: Offset(1, 1), color: Color(0x33000000))],
        ),
      ),
    );
  }

  Widget _buildTopBar(BuildContext context) {
    return Row(
      children: [
        LobbyComicIconButton(
          onTap: () {
            if (_timerStarted) {
              _timerController?.stop();
            }
            context.pop();
          },
          child: const Icon(Icons.chevron_left, size: 32),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Transform.rotate(
              angle: 0.017,
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.black, width: 5),
                  boxShadow: const [BoxShadow(offset: Offset(4, 4), color: Colors.black)],
                ),
                child: RichText(
                  textAlign: TextAlign.center,
                  text: TextSpan(
                    children: [
                      TextSpan(
                        text: 'GAME ',
                        style: GoogleFonts.bangers(
                          fontSize: 28,
                          color: const Color(0xFFDC2626),
                          shadows: const [
                            Shadow(offset: Offset(2, 2), color: Colors.black),
                          ],
                        ),
                      ),
                      TextSpan(
                        text: 'ON!',
                        style: GoogleFonts.bangers(
                          fontSize: 28,
                          color: const Color(0xFF2563EB),
                          shadows: const [
                            Shadow(offset: Offset(2, 2), color: Colors.black),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        _buildTimerBadge(),
      ],
    );
  }

  Widget _buildTimerBadge() {
    final isUrgent = _timerStarted && _hasTimer && _timeLeft < 30;
    final display = _hasTimer ? _formatTime(_timeLeft) : '∞';

    return AnimatedBuilder(
      animation: _pulseAnim,
      builder: (context, child) {
        return Transform.scale(
          scale: isUrgent ? _pulseAnim.value : 1.0,
          child: child,
        );
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        constraints: const BoxConstraints(minWidth: 80),
        decoration: BoxDecoration(
          color: _timerBg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.black, width: 5),
          boxShadow: const [BoxShadow(offset: Offset(4, 4), color: Colors.black)],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.access_time, size: 20, weight: 700),
            const SizedBox(height: 2),
            Text(
              display,
              style: GoogleFonts.bangers(
                fontSize: 22,
                height: 1,
                shadows: const [Shadow(offset: Offset(2, 2), color: Color(0x33000000))],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTitleHeroCard(Movie movie) {
    return Transform.rotate(
      angle: -0.017,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.black, width: 8),
          boxShadow: const [BoxShadow(offset: Offset(8, 8), color: Colors.black)],
        ),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (_timerStarted) ...[
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Color(0xFF9333EA),
                          Color(0xFFEC4899),
                          Color(0xFFF97316),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: Colors.black, width: 5),
                      boxShadow: const [
                        BoxShadow(offset: Offset(4, 4), color: Colors.black),
                      ],
                    ),
                    alignment: Alignment.center,
                    child: Transform.rotate(
                      angle: -0.06,
                      child: Text(
                        'ACT IT!',
                        style: GoogleFonts.bangers(
                          fontSize: 40,
                          color: Colors.white,
                          shadows: const [
                            Shadow(offset: Offset(3, 3), color: Colors.black),
                            Shadow(offset: Offset(4, 4), color: Color(0x80000000)),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
                if (_movieRevealed)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        movie.title,
                        textAlign: TextAlign.center,
                        maxLines: 5,
                        style: GoogleFonts.bangers(
                          fontSize: 48,
                          height: 1.05,
                          color: _timerStarted ? const Color(0xFF1E3A8A) : const Color(0xFF1F2937),
                          shadows: const [
                            Shadow(offset: Offset(2, 2), color: Color(0x14000000)),
                          ],
                        ),
                      ),
                    ),
                  )
                else
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 24),
                    child: Column(
                      children: [
                        const Text('🎬', style: TextStyle(fontSize: 56)),
                        const SizedBox(height: 12),
                        Text(
                          'MOVIE HIDDEN',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.bangers(
                            fontSize: 36,
                            color: const Color(0xFF6B7280),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'ONLY THE ACTOR SHOULD PEEK!',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.bangers(
                            fontSize: 16,
                            color: const Color(0xFF9CA3AF),
                          ),
                        ),
                      ],
                    ),
                  ),
                if (!_hasUnlimitedSkips && _movieRevealed) ...[
                  const SizedBox(height: 12),
                  Text(
                    _atSkipLimit
                        ? 'SKIP POOL ONLY'
                        : '${_skipsRemaining ?? 0} SKIPS LEFT',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.bangers(
                      fontSize: 18,
                      color: _atSkipLimit
                          ? const Color(0xFFF97316)
                          : const Color(0xFF6B7280),
                    ),
                  ),
                ],
                const SizedBox(height: 20),
                if (!_timerStarted && !_movieRevealed)
                  RevealComicActionButton(
                    label: 'START!',
                    color: const Color(0xFF22C55E),
                    showShine: true,
                    shineController: _shineController,
                    onTap: _startTimer,
                  )
                else if (!_timerStarted && _movieRevealed)
                  widget.settings.skipLimit == 0
                      ? RevealComicActionButton(
                          label: 'START!',
                          color: const Color(0xFF22C55E),
                          showShine: true,
                          shineController: _shineController,
                          onTap: _startTimer,
                        )
                      : Row(
                          children: [
                            Expanded(
                              child: IgnorePointer(
                                ignoring: !_canSkip,
                                child: Opacity(
                                  opacity: _canSkip ? 1 : 0.45,
                                  child: RevealComicActionButton(
                                    label: 'SKIP!',
                                    color: const Color(0xFFF97316),
                                    playClickSound: false,
                                    onTap: _nextMovie,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: RevealComicActionButton(
                                label: 'START!',
                                color: const Color(0xFF22C55E),
                                showShine: true,
                                shineController: _shineController,
                                onTap: _startTimer,
                              ),
                            ),
                          ],
                        )
                else if (_rolling)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: RevealComicActionButton(
                              label: 'STOP!',
                              color: const Color(0xFFEF4444),
                              onTap: _confirmStopGame,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: IgnorePointer(
                              ignoring: _swappingRollingMovie || !_canSkip,
                              child: Opacity(
                                opacity:
                                    (_swappingRollingMovie || !_canSkip) ? 0.45 : 1,
                                child: RevealComicActionButton(
                                  label: 'SKIP!',
                                  color: const Color(0xFFF59E0B),
                                  playClickSound: false,
                                  onTap: _skipRollingMovie,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      IgnorePointer(
                        ignoring: _swappingRollingMovie,
                        child: Opacity(
                          opacity: _swappingRollingMovie ? 0.45 : 1,
                          child: RevealComicActionButton(
                            label: 'GUESSED!',
                            color: const Color(0xFF22C55E),
                            playClickSound: false,
                            onTap: _recordGuessedRolling,
                          ),
                        ),
                      ),
                    ],
                  )
                else // Classic Mode
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: RevealComicActionButton(
                              label: 'STOP!',
                              color: const Color(0xFFEF4444),
                              onTap: _confirmStopGame,
                            ),
                          ),
                          if (widget.settings.skipLimit != 0) ...[
                            const SizedBox(width: 12),
                            Expanded(
                              child: IgnorePointer(
                                ignoring: _swappingRollingMovie || !_canSkip,
                                child: Opacity(
                                  opacity:
                                      (_swappingRollingMovie || !_canSkip) ? 0.45 : 1,
                                  child: RevealComicActionButton(
                                    label: 'SKIP!',
                                    color: const Color(0xFFF97316),
                                    playClickSound: false,
                                    onTap: _skipOneVsOneMovie,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 12),
                      IgnorePointer(
                        ignoring: _swappingRollingMovie,
                        child: Opacity(
                          opacity: _swappingRollingMovie ? 0.45 : 1,
                          child: RevealComicActionButton(
                            label: 'GUESSED!',
                            color: const Color(0xFF22C55E),
                            playClickSound: false,
                            onTap: _recordGuessedOneVsOne,
                          ),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
            if (_swappingRollingMovie)
              Positioned.fill(
                child: Material(
                  color: Colors.white.withValues(alpha: 0.92),
                  borderRadius: BorderRadius.circular(14),
                  child: const Center(
                    child: CircularProgressIndicator(color: Color(0xFF7C3AED)),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailsCard(Movie movie) {
    final cast = movie.cast;
    return Transform.rotate(
      angle: 0.017,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.black, width: 8),
          boxShadow: const [BoxShadow(offset: Offset(6, 6), color: Colors.black)],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: _buildMetaChip(
                    label: movie.language.isNotEmpty ? movie.language : '—',
                    color: const Color(0xFF9333EA),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildMetaChip(
                    label: movie.decade.isNotEmpty ? movie.decade : '—',
                    color: const Color(0xFF3B82F6),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildMetaChip(
                    label: movie.difficulty.isNotEmpty ? movie.difficulty : '—',
                    color: _difficultyColor(movie.difficulty),
                  ),
                ),
              ],
            ),
            if (cast.isNotEmpty) ...[
              const SizedBox(height: 20),
              Row(
                children: [
                  const Text('🎭', style: TextStyle(fontSize: 22)),
                  const SizedBox(width: 8),
                  Text('CAST:', style: GoogleFonts.bangers(fontSize: 20)),
                ],
              ),
              const SizedBox(height: 8),
              ...cast.map(
                (actor) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE9D5FF),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.black, width: 3),
                      boxShadow: const [BoxShadow(offset: Offset(2, 2), color: Colors.black)],
                    ),
                    child: Text(actor, style: GoogleFonts.bangers(fontSize: 18)),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildMetaChip({required String label, required Color color}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.black, width: 4),
        boxShadow: const [BoxShadow(offset: Offset(3, 3), color: Colors.black)],
      ),
      alignment: Alignment.center,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          label.toUpperCase(),
          textAlign: TextAlign.center,
          style: GoogleFonts.bangers(
            fontSize: 18,
            color: Colors.white,
            shadows: const [Shadow(offset: Offset(2, 2), color: Color(0x4D000000))],
          ),
        ),
      ),
    );
  }

  Widget _buildPreStartCountdownOverlay() {
    final n = _preStartCountdown!;
    return Positioned.fill(
      child: Material(
        color: Colors.black.withValues(alpha: 0.72),
        child: Center(
          child: TweenAnimationBuilder<double>(
            key: ValueKey(n),
            tween: Tween(begin: 0.6, end: 1.0),
            duration: const Duration(milliseconds: 350),
            curve: Curves.elasticOut,
            builder: (context, scale, child) => Transform.scale(scale: scale, child: child),
            child: Container(
              width: 160,
              height: 160,
              decoration: BoxDecoration(
                color: const Color(0xFFFACC15),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.black, width: 8),
                boxShadow: const [BoxShadow(offset: Offset(8, 8), color: Colors.black)],
              ),
              alignment: Alignment.center,
              child: Text(
                '$n',
                style: GoogleFonts.bangers(
                  fontSize: 96,
                  color: Colors.white,
                  height: 1,
                  shadows: const [
                    Shadow(offset: Offset(4, 4), color: Colors.black),
                    Shadow(offset: Offset(5, 5), color: Color(0x80000000)),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildActNowBanner() {
    return AnimatedOpacity(
      opacity: _timerStarted ? 1.0 : 0.0,
      duration: const Duration(milliseconds: 300),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 24),
        decoration: BoxDecoration(
          color: const Color(0xFFEC4899),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.black, width: 8),
          boxShadow: const [BoxShadow(offset: Offset(6, 6), color: Colors.black)],
        ),
        alignment: Alignment.center,
        child: Text(
          'ACT NOW!',
          style: GoogleFonts.bangers(
            fontSize: 40,
            color: Colors.white,
            shadows: const [
              Shadow(offset: Offset(3, 3), color: Colors.black),
              Shadow(offset: Offset(4, 4), color: Color(0x80000000)),
            ],
          ),
        ),
      ),
    );
  }
}
