import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/widgets/ad_scaffold.dart';
import '../../core/widgets/comic_dot_pattern.dart';
import '../../services/analytics_service.dart';
import '../setup/lobby_comic_icon_button.dart';
import '../setup/lobby_comic_nav_button.dart';
import 'howto_step_card.dart';

class HowToScreen extends StatefulWidget {
  const HowToScreen({super.key});

  @override
  State<HowToScreen> createState() => _HowToScreenState();
}

class _HowToScreenState extends State<HowToScreen> with SingleTickerProviderStateMixin {
  static const _steps = [
    (
      text:
          'PICK A MODE — Classic Mode (one movie each turn) or Rolling (guess as many as you can before time)!',
      color: Color(0xFF7C3AED),
      emoji: '🎮',
    ),
    (
      text: 'SET FILTERS — language, era, level & timer apply to BOTH modes!',
      color: Color(0xFF9333EA),
      emoji: '⚙️',
    ),
    (
      text: 'GET A MOVIE — the app picks one at random from your filters!',
      color: Color(0xFF3B82F6),
      emoji: '🎬',
    ),
    (
      text:
          'ONLY the actor sneaks a peek at the title & clues on the phone — keep it secret!',
      color: Color(0xFFF97316),
      emoji: '🤫',
    ),
    (
      text: 'TAP NEXT! before START if you want a different movie — same filters!',
      color: Color(0xFFFACC15),
      emoji: '🔄',
    ),
    (
      text:
          'PRESS START! ACT IT pops up — the round is LIVE. Mime only; no talking or sound effects!',
      color: Color(0xFF22C55E),
      emoji: '🎭',
    ),
    (
      text: 'YOUR TEAM guesses out loud — beat the buzzer whenever a timer is on!',
      color: Color(0xFFEC4899),
      emoji: '⏱️',
    ),
    (
      text:
          'Classic Mode: STOP ends the round. Rolling: GUESSED scores & loads another; SKIP passes; STOP ends early with a recap!',
      color: Color(0xFFEF4444),
      emoji: '🏁',
    ),
  ];

  @override
  void initState() {
    super.initState();
    AnalyticsService.instance.logEvent('how_to_play_viewed');
  }

  @override
  void dispose() {
    super.dispose();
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
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        LobbyComicIconButton(
                          onTap: () => context.pop(),
                          child: const Icon(Icons.chevron_left, size: 32),
                        ),
                        const SizedBox(height: 24),
                        Stack(
                          clipBehavior: Clip.none,
                          children: [
                            Transform.rotate(
                              angle: 0.017,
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
                                        text: 'HOW TO ',
                                        style: GoogleFonts.bangers(
                                          fontSize: 36,
                                          color: const Color(0xFFDC2626),
                                          shadows: const [
                                            Shadow(offset: Offset(3, 3), color: Colors.black),
                                          ],
                                        ),
                                      ),
                                      TextSpan(
                                        text: 'PLAY!',
                                        style: GoogleFonts.bangers(
                                          fontSize: 36,
                                          color: const Color(0xFF2563EB),
                                          shadows: const [
                                            Shadow(offset: Offset(3, 3), color: Colors.black),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: Colors.black, width: 8),
                          boxShadow: const [
                            BoxShadow(offset: Offset(6, 6), color: Colors.black),
                          ],
                        ),
                        child: ListView.separated(
                          itemCount: _steps.length + 1,
                          separatorBuilder: (_, __) => const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            if (index == _steps.length) {
                              return _buildRulesBanner();
                            }
                            final step = _steps[index];
                            return HowToStepCard(
                              number: index + 1,
                              text: step.text,
                              accentColor: step.color,
                              emoji: step.emoji,
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 84),
                ],
              ),
            ),
            Positioned(
              left: 24,
              right: 24,
              bottom: 24,
              child: Row(
                children: [
                  Expanded(
                    child: LobbyComicNavButton(
                      label: 'BACK!',
                      color: const Color(0xFF9CA3AF),
                      compact: true,
                      onTap: () => context.pop(),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: LobbyComicNavButton(
                      label: 'START GAME!',
                      color: const Color(0xFF22C55E),
                      compact: true,
                      showShine: true,
                      showPlayIcon: true,
                      onTap: () {
                        AnalyticsService.instance.logEvent('start_game_from_howto');
                        context.go('/setup');
                      },
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRulesBanner() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
      decoration: BoxDecoration(
        color: const Color(0xFFEC4899),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.black, width: 4),
        boxShadow: const [BoxShadow(offset: Offset(3, 3), color: Colors.black)],
      ),
      child: Text(
        'HAVE FUN — IT\'S DUMB CHARADES, NOT A FILM EXAM!',
        textAlign: TextAlign.center,
        style: GoogleFonts.bangers(
          fontSize: 18,
          color: Colors.white,
          height: 1.1,
          shadows: const [
            Shadow(offset: Offset(2, 2), color: Colors.black),
            Shadow(offset: Offset(3, 3), color: Color(0x4D000000)),
          ],
        ),
      ),
    );
  }
}
