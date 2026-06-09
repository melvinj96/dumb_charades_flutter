import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/constants/game_constants.dart';
import '../../core/widgets/ad_scaffold.dart';
import '../../core/widgets/screen_background_image.dart';
import '../../models/game_mode.dart';
import '../../models/game_settings.dart';
import '../../services/analytics_service.dart';
import '../../services/settings_service.dart';
import 'lobby_comic_icon_button.dart';
import 'lobby_comic_game_mode_select.dart';
import 'lobby_comic_multi_select.dart';
import 'lobby_comic_nav_button.dart';
import 'lobby_comic_team_setup.dart';
import 'lobby_comic_skip_limit_setting.dart';
import 'lobby_comic_timer_setting.dart';

class SetupWizardScreen extends StatefulWidget {
  const SetupWizardScreen({super.key, this.initialSettings});

  final GameSettings? initialSettings;

  @override
  State<SetupWizardScreen> createState() => _SetupWizardScreenState();
}

class _SetupWizardScreenState extends State<SetupWizardScreen>
    with SingleTickerProviderStateMixin {
  int _currentStep = 0;
  static const int _totalSteps = 6;

  late GameMode _gameMode;
  late List<String> _teamNames;
  late List<String> _selectedLanguages;
  late List<String> _selectedTimePeriods;
  late int _timerMinutes;
  late int _skipLimit;

  static const _stepVerbs = ['CHOOSE', 'PICK', 'PICK', 'SELECT', 'SET', 'SET'];
  static const _stepNouns = [
    'MODE!',
    'TEAMS!',
    'LANGUAGE!',
    'ERA!',
    'TIMER!',
    'SKIPS!',
  ];

  @override
  void initState() {
    super.initState();
    final init = widget.initialSettings;
    _gameMode = init?.gameMode ?? GameMode.oneVsOne;
    _teamNames = List.from(
      init?.teamNames ?? GameConstants.defaultTeamNames(GameConstants.defaultTeamCount),
    );
    _selectedLanguages = List.from(init?.selectedLanguages ?? []);
    _selectedTimePeriods = List.from(init?.selectedDecades ?? []);

    final timerSeconds =
        init?.timerSeconds ?? SettingsService.defaultTimerSeconds;
    _timerMinutes = _minutesFromSeconds(timerSeconds);
    _skipLimit = init?.skipLimit ?? GameConstants.defaultSkipLimit;
  }

  @override
  void dispose() {
    super.dispose();
  }

  int _minutesFromSeconds(int seconds) {
    if (seconds <= 0) return 0;
    return (seconds / 60).round().clamp(0, 10);
  }

  int get _timerSeconds => _timerMinutes <= 0 ? 0 : _timerMinutes * 60;

  bool get _canAdvance {
    switch (_currentStep) {
      case 1:
        return _teamNames.every((name) => name.trim().isNotEmpty);
      case 2:
        return _selectedLanguages.isNotEmpty;
      default:
        return true;
    }
  }

  void _setTeamCount(int count) {
    setState(() {
      if (count == _teamNames.length) return;
      if (count > _teamNames.length) {
        for (var i = _teamNames.length; i < count; i++) {
          _teamNames.add(GameConstants.defaultTeamName(i));
        }
      } else {
        _teamNames = _teamNames.sublist(0, count);
      }
    });
  }

  void _setTeamName(int index, String name) {
    setState(() => _teamNames[index] = name);
  }

  void _toggleSelection(String item, List<String> list) {
    setState(() {
      if (list.contains(item)) {
        list.remove(item);
      } else {
        list.add(item);
      }
    });
  }

  void _back() {
    if (_currentStep > 0) {
      setState(() => _currentStep--);
    } else {
      if (context.canPop()) {
        context.pop();
      } else {
        context.go('/home');
      }
    }
  }

  void _next() {
    if (!_canAdvance) return;
    if (_currentStep < _totalSteps - 1) {
      setState(() => _currentStep++);
      return;
    }
    _finish();
  }

  void _finish() {
    final settings = GameSettings(
      gameMode: _gameMode,
      teamNames: _teamNames.map((n) => n.trim()).toList(),
      selectedLanguages: _selectedLanguages,
      selectedDecades: _selectedTimePeriods,
      selectedDifficulties: const [],
      timerSeconds: _timerSeconds,
      skipLimit: _skipLimit,
    );
    AnalyticsService.instance.logEvent('game_setup_completed', {
      'game_mode': _gameMode.analyticsValue,
      'team_count': _teamNames.length,
      'language_or_category': _selectedLanguages.join(','),
      'decade': _selectedTimePeriods.isEmpty ? 'all' : _selectedTimePeriods.join(','),
      'difficulty': 'all',
      'timer_duration': _timerSeconds,
      'skip_limit': _skipLimit == GameConstants.skipLimitUnlimited
          ? 'unlimited'
          : _skipLimit.toString(),
    });
    context.push('/movie-reveal', extra: settings);
  }

  @override
  Widget build(BuildContext context) {
    return AdScaffold(
      backgroundColor: const Color(0xFF7B2CBF),
      body: Stack(
        fit: StackFit.expand,
        children: [
          ScreenBackgroundImage(assetPath: GameConstants.setupBackgroundAsset),
          SafeArea(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 24, 24, 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        LobbyComicIconButton(
                          onTap: _back,
                          child: const Icon(Icons.chevron_left, size: 32),
                        ),
                        const SizedBox(height: 24),
                        Stack(
                          clipBehavior: Clip.none,
                          children: [
                            Transform.rotate(
                              angle: -0.017,
                              child: Container(
                                width: double.infinity,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 16,
                                  horizontal: 24,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(color: Colors.black, width: 8),
                                  boxShadow: const [
                                    BoxShadow(offset: Offset(6, 6), color: Colors.black),
                                  ],
                                ),
                                child: RichText(
                                  textAlign: TextAlign.center,
                                  text: TextSpan(
                                    children: [
                                      TextSpan(
                                        text: '${_stepVerbs[_currentStep]} ',
                                        style: GoogleFonts.bangers(
                                          fontSize: 36,
                                          color: const Color(0xFFDC2626),                                          
                                        ),
                                      ),
                                      TextSpan(
                                        text: _stepNouns[_currentStep],
                                        style: GoogleFonts.bangers(
                                          fontSize: 36,
                                          color: const Color(0xFF2563EB),                                          
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: List.generate(_totalSteps, (i) {
                            final isActive = i == _currentStep;
                            final isDone = i < _currentStep;
                            return AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              width: isActive ? 24 : 16,
                              height: isActive ? 24 : 16,
                              margin: const EdgeInsets.symmetric(horizontal: 4),
                              decoration: BoxDecoration(
                                color: isActive
                                    ? const Color(0xFFFACC15)
                                    : isDone
                                        ? const Color(0xFF4ADE80)
                                        : const Color(0xFFD1D5DB),
                                shape: BoxShape.circle,
                                border: Border.all(color: Colors.black, width: 3),
                                boxShadow: const [
                                  BoxShadow(offset: Offset(2, 2), color: Colors.black),
                                ],
                              ),
                            );
                          }),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 300),
                        transitionBuilder: (child, animation) {
                          final slide = Tween<Offset>(
                            begin: const Offset(1, 0),
                            end: Offset.zero,
                          ).animate(
                            CurvedAnimation(
                              parent: animation,
                              curve: Curves.easeOutBack,
                            ),
                          );
                          return SlideTransition(position: slide, child: child);
                        },
                        child: KeyedSubtree(
                          key: ValueKey(_currentStep),
                          child: SingleChildScrollView(child: _buildStepContent()),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 100),
                ],
              ),
            ),
            Positioned(
              left: 24,
              right: 24,
              bottom: 24,
              child: _buildBottomNav(),
            ),
          ],
        ),
    );
  }

  Widget _buildStepContent() {
    switch (_currentStep) {
      case 0:
        return LobbyComicGameModeSelect(
          selected: _gameMode,
          onSelect: (m) => setState(() => _gameMode = m),
        );
      case 1:
        return LobbyComicTeamSetup(
          teamCount: _teamNames.length,
          teamNames: _teamNames,
          onTeamCountChanged: _setTeamCount,
          onTeamNameChanged: _setTeamName,
        );
      case 2:
        return LobbyComicMultiSelect(
          options: GameConstants.languages,
          selected: _selectedLanguages,
          onToggle: (item) => _toggleSelection(item, _selectedLanguages),
        );
      case 3:
        return LobbyComicMultiSelect(
          options: GameConstants.decades,
          selected: _selectedTimePeriods,
          onToggle: (item) => _toggleSelection(item, _selectedTimePeriods),
        );
      case 4:
        return LobbyComicTimerSetting(
          minutes: _timerMinutes,
          onChange: (v) => setState(() => _timerMinutes = v),
        );
      case 5:
        return LobbyComicSkipLimitSetting(
          skipLimit: _skipLimit,
          onChange: (v) => setState(() => _skipLimit = v),
        );
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildBottomNav() {
    final isLast = _currentStep == _totalSteps - 1;
    return Row(
      children: [
        if (_currentStep > 0) ...[
          Expanded(
            child: LobbyComicNavButton(
              label: 'BACK!',
              color: const Color(0xFF9CA3AF),
              onTap: _back,
            ),
          ),
          const SizedBox(width: 16),
        ],
        Expanded(
          child: LobbyComicNavButton(
            label: isLast ? "LET'S GO!" : 'NEXT!',
            color: isLast ? const Color(0xFF22C55E) : const Color(0xFF3B82F6),
            showShine: isLast,
            showPlayIcon: isLast,
            enabled: _canAdvance,
            onTap: _next,
          ),
        ),
      ],
    );
  }
}
