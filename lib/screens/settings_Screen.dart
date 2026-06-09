import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../app/theme.dart';
import '../core/constants/app_config.dart';
import '../core/constants/game_constants.dart';
import '../core/widgets/ad_scaffold.dart';
import '../core/widgets/comic_background.dart';
import '../services/analytics_service.dart';
import '../services/music_service.dart';
import '../services/premium_service.dart';
import '../services/settings_service.dart';
import '../services/sfx_service.dart';
import 'setup/lobby_comic_nav_button.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late bool _sound;
  late bool _vibration;
  late int _defaultTimer;

  @override
  void initState() {
    super.initState();
    _sound = SettingsService.soundEnabled;
    _vibration = SettingsService.vibrationEnabled;
    _defaultTimer = SettingsService.defaultTimerSeconds;
  }

  @override
  Widget build(BuildContext context) {
    return AdScaffold(
      body: ComicBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildTitleCard(),
                const SizedBox(height: 20),
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        _buildPremiumCard(),
                        const SizedBox(height: 14),
                        _settingCard(
                          title: 'Sound Effects',
                          subtitle:
                              'Background music, button clicks, and timer audio',
                          icon: Icons.volume_up_rounded,
                          iconColor: const Color(0xFF3B82F6),
                          child: _buildStyledSwitch(
                            value: _sound,
                            onChanged: (v) async {
                              await SettingsService.setSoundEnabled(v);
                              await MusicService.onSoundSettingChanged(v);
                              if (!v) await SfxService.stopAll();
                              setState(() => _sound = v);
                            },
                          ),
                        ),
                        const SizedBox(height: 14),
                        _settingCard(
                          title: 'Vibration',
                          subtitle: 'Haptic feedback for actions and timers',
                          icon: Icons.vibration_rounded,
                          iconColor: const Color(0xFFDC2626),
                          child: _buildStyledSwitch(
                            value: _vibration,
                            onChanged: (v) async {
                              await SettingsService.setVibrationEnabled(v);
                              setState(() => _vibration = v);
                            },
                          ),
                        ),
                        const SizedBox(height: 14),
                        _buildTimerCard(),
                        if (AppConfig.hasPrivacyPolicyUrl) ...[
                          const SizedBox(height: 14),
                          _buildPrivacyCard(),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                LobbyComicNavButton(
                  label: 'BACK!',
                  color: const Color(0xFF3B82F6),
                  compact: true,
                  onTap: () => context.pop(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _openPrivacyPolicy() async {
    AnalyticsService.instance.logEvent('privacy_policy_opened');
    final uri = Uri.parse(AppConfig.privacyPolicyUrl);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      if (!mounted) return;
      _showSnack('Could not open privacy policy link.');
    }
  }

  Future<void> _buyPremium() async {
    AnalyticsService.instance.logEvent('premium_buy_tapped');
    final ok = await PremiumService.instance.buyPremium();
    if (!ok && mounted) {
      _showSnack('Purchase unavailable right now. Please try again later.');
    }
  }

  Future<void> _restorePurchases() async {
    AnalyticsService.instance.logEvent('premium_restore_tapped');
    await PremiumService.instance.restorePurchases();
    if (!mounted) return;
    _showSnack(
      PremiumService.instance.isPremium
          ? 'Premium restored. Ads removed!'
          : 'No previous purchase found to restore.',
    );
  }

  void _showSnack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Widget _buildPrivacyCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: AppTheme.comicCard(
        fill: const Color(0xFFEFF6FF),
        borderRadius: 16,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.privacy_tip_rounded, color: Color(0xFF2563EB), size: 24),
              SizedBox(width: 10),
              Text(
                'Privacy Policy',
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 18,
                  color: AppTheme.comicBlack,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Text(
            'Learn how we handle settings, ads, and purchases.',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: Color(0xFF334155),
            ),
          ),
          const SizedBox(height: 12),
          LobbyComicNavButton(
            label: 'VIEW POLICY',
            color: const Color(0xFF3B82F6),
            compact: true,
            onTap: _openPrivacyPolicy,
          ),
        ],
      ),
    );
  }

  Widget _buildPremiumCard() {
    return ListenableBuilder(
      listenable: PremiumService.instance,
      builder: (context, _) {
        final premium = PremiumService.instance;
        if (premium.isPremium) {
          return _premiumActiveCard();
        }
        return _premiumOfferCard(premium);
      },
    );
  }

  Widget _premiumActiveCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: AppTheme.comicCard(
        fill: const Color(0xFFDCFCE7),
        borderRadius: 16,
      ),
      child: Row(
        children: [
          Container(
            height: 46,
            width: 46,
            decoration: BoxDecoration(
              color: AppTheme.comicGreen.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppTheme.comicBlack, width: 2),
            ),
            child: const Icon(
              Icons.verified_rounded,
              color: Color(0xFF16A34A),
              size: 26,
            ),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Premium Active',
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 17,
                    color: AppTheme.comicBlack,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Thanks for your support! Ads are removed.',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                    color: Color(0xFF475569),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _premiumOfferCard(PremiumService premium) {
    final price = premium.premiumPrice;
    final buyLabel = price == null ? 'REMOVE ADS!' : 'REMOVE ADS — $price';
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: AppTheme.comicCard(
        fill: const Color(0xFFFFF7D6),
        borderRadius: 16,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                height: 46,
                width: 46,
                decoration: BoxDecoration(
                  color: AppTheme.comicYellow.withValues(alpha: 0.4),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppTheme.comicBlack, width: 2),
                ),
                child: const Icon(
                  Icons.workspace_premium_rounded,
                  color: Color(0xFFCA8A04),
                  size: 26,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Go Ad-Free',
                      style: TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 18,
                        color: AppTheme.comicBlack,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'One-time purchase. Removes all banner and full-screen ads.',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                        color: Color(0xFF475569),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          LobbyComicNavButton(
            label: premium.purchasePending ? 'PLEASE WAIT…' : buyLabel,
            color: AppTheme.comicGreen,
            compact: true,
            enabled: !premium.purchasePending,
            onTap: _buyPremium,
          ),
          const SizedBox(height: 6),
          Center(
            child: TextButton(
              onPressed: premium.purchasePending ? null : _restorePurchases,
              child: const Text(
                'Restore Purchases',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 13,
                  color: Color(0xFF2563EB),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTitleCard() {
    return Transform.rotate(
      angle: -0.012,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 20),
        decoration: AppTheme.comicCard(
          fill: Colors.white,
          borderRadius: 18,
          shadowOffset: const Offset(6, 6),
        ),
        child: const Column(
          children: [
            Text(
              'SETTINGS!',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 34,
                fontWeight: FontWeight.w900,
                letterSpacing: 0.8,
                color: Color(0xFF9333EA),
              ),
            ),
            SizedBox(height: 4),
            Text(
              'Tune your game experience',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: AppTheme.comicBlack,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStyledSwitch({
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Transform.scale(
      scale: 1.05,
      child: Switch(
        value: value,
        activeColor: AppTheme.comicYellow,
        activeTrackColor: AppTheme.comicGreen,
        inactiveThumbColor: Colors.white,
        inactiveTrackColor: const Color(0xFFBDBDBD),
        trackOutlineColor: const WidgetStatePropertyAll(AppTheme.comicBlack),
        onChanged: onChanged,
      ),
    );
  }

  Widget _buildTimerCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: AppTheme.comicCard(
        fill: const Color(0xFFFFF7D6),
        borderRadius: 16,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.timer_rounded, color: Color(0xFF2563EB), size: 24),
              SizedBox(width: 10),
              Text(
                'Default Timer',
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 18,
                  color: AppTheme.comicBlack,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Text(
            'Pick the starting timer for every new game',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: Color(0xFF334155),
            ),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<int>(
            value: _defaultTimer,
            isExpanded: true,
            decoration: InputDecoration(
              filled: true,
              fillColor: Colors.white,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 12,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(
                  color: AppTheme.comicBlack,
                  width: 2.5,
                ),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(
                  color: AppTheme.comicBlack,
                  width: 2.5,
                ),
              ),
            ),
            items: GameConstants.timerPresets
                .map(
                  (p) => DropdownMenuItem(
                    value: p.seconds,
                    child: Text(
                      p.label,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        color: AppTheme.comicBlack,
                      ),
                    ),
                  ),
                )
                .toList(),
            onChanged: (v) async {
              if (v == null) return;
              await SettingsService.setDefaultTimerSeconds(v);
              setState(() => _defaultTimer = v);
            },
          ),
        ],
      ),
    );
  }

  Widget _settingCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color iconColor,
    required Widget child,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: AppTheme.comicCard(fill: Colors.white),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            height: 46,
            width: 46,
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppTheme.comicBlack, width: 2),
            ),
            child: Icon(icon, color: iconColor, size: 24),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 17,
                    color: AppTheme.comicBlack,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                    color: Color(0xFF475569),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            decoration: BoxDecoration(
              color: const Color(0xFFF1F5F9),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppTheme.comicBlack, width: 2),
            ),
            child: child,
          ),
        ],
      ),
    );
  }
}
