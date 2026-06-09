import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/game_constants.dart';
import '../../core/widgets/ad_scaffold.dart';
import '../../core/widgets/screen_background_image.dart';
import '../../services/analytics_service.dart';
import '../../services/premium_service.dart';
import 'home_animated_comic_button.dart';
import 'home_comic_text.dart';
import 'home_pulse.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with TickerProviderStateMixin {
  late AnimationController _titleController;
  late AnimationController _pulseController;
  late Animation<Offset> _titleSlide;
  late Animation<double> _titleFade;
  late Animation<double> _pulseScale;

  @override
  void initState() {
    super.initState();
    AnalyticsService.instance.logEvent('home_viewed');

    _titleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _titleSlide = Tween<Offset>(begin: const Offset(0, -0.5), end: Offset.zero).animate(
      CurvedAnimation(parent: _titleController, curve: Curves.elasticOut),
    );
    _titleFade = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _titleController, curve: Curves.easeIn),
    );

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );
    _pulseScale = Tween<double>(begin: 1.0, end: 1.05).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    _titleController.forward();
    Future.delayed(const Duration(milliseconds: 900), () {
      if (mounted) _pulseController.repeat(reverse: true);
    });
  }

  @override
  void dispose() {
    _titleController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  Future<void> _buyPremium() async {
    if (PremiumService.instance.purchasePending) return;
    AnalyticsService.instance.logEvent('premium_buy_tapped');
    final ok = await PremiumService.instance.buyPremium();
    if (!ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Purchase unavailable right now. Please try again later.'),
        ),
      );
    }
  }

  String _removeAdsLabel(PremiumService premium) {
    if (premium.purchasePending) return 'PLEASE WAIT…';
    final price = premium.premiumPrice;
    return price == null ? 'REMOVE ADS!' : 'REMOVE ADS — $price';
  }

  @override
  Widget build(BuildContext context) {
    return AdScaffold(
      backgroundColor: const Color(0xFF7B2CBF),
      body: Stack(
        fit: StackFit.expand,
        children: [
          ScreenBackgroundImage(assetPath: GameConstants.homeBackgroundAsset),
          SafeArea(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SlideTransition(
                        position: _titleSlide,
                        child: FadeTransition(
                          opacity: _titleFade,
                          child: HomePulse(
                            scale: _pulseScale,
                            child: Transform.rotate(
                              angle: 0.017,
                              child: Container(
                                padding: const EdgeInsets.all(24),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(24),
                                  border: Border.all(color: Colors.black, width: 8),
                                  boxShadow: const [
                                    BoxShadow(offset: Offset(8, 8), color: Colors.black),
                                  ],
                                ),
                                child: const Column(
                                  children: [
                                    HomeComicText(
                                      text: 'DUMB',
                                      color: Color(0xFFDC2626),
                                    ),
                                    HomeComicText(
                                      text: 'CHARADES!',
                                      color: Color(0xFF2563EB),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 48),
                      HomePulse(
                        scale: _pulseScale,
                        child: HomeAnimatedComicButton(
                          label: 'START GAME!',
                          icon: Icons.play_arrow,
                          color: const Color(0xFF22C55E),
                          delayMs: 200,
                          onTap: () {
                            AnalyticsService.instance.logEvent('start_game_tapped');
                            context.push('/setup');
                          },
                        ),
                      ),
                      const SizedBox(height: 24),
                      HomePulse(
                        scale: _pulseScale,
                        child: HomeAnimatedComicButton(
                          label: 'HOW TO PLAY!',
                          icon: Icons.help_outline,
                          color: const Color(0xFF3B82F6),
                          delayMs: 300,
                          onTap: () {
                            AnalyticsService.instance.logEvent('how_to_play_opened');
                            context.push('/howto');
                          },
                        ),
                      ),
                      const SizedBox(height: 24),
                      HomePulse(
                        scale: _pulseScale,
                        child: HomeAnimatedComicButton(
                          label: 'SETTINGS!',
                          icon: Icons.settings,
                          color: const Color(0xFF9333EA),
                          delayMs: 400,
                          onTap: () {
                            AnalyticsService.instance.logEvent('settings_opened');
                            context.push('/settings');
                          },
                        ),
                      ),
                      ListenableBuilder(
                        listenable: PremiumService.instance,
                        builder: (context, _) {
                          final premium = PremiumService.instance;
                          if (premium.isPremium) return const SizedBox.shrink();
                          return Column(
                            children: [
                              const SizedBox(height: 24),
                              HomePulse(
                                scale: _pulseScale,
                                child: HomeAnimatedComicButton(
                                  label: _removeAdsLabel(premium),
                                  icon: Icons.workspace_premium,
                                  color: const Color(0xFFEAB308),
                                  delayMs: 500,
                                  compact: true,
                                  onTap: _buyPremium,
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
