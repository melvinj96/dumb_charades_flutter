import 'dart:async';

import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../core/constants/ad_constants.dart';
import 'analytics_service.dart';
import 'premium_service.dart';
import 'settings_service.dart';

/// Central AdMob facade: banner eligibility, interstitial preload, and frequency capping.
class AdService {
  static AdService? _instance;
  static AdService get instance => _instance ??= AdService._();

  AdService._();

  InterstitialAd? _interstitialAd;
  bool _loadingInterstitial = false;

  int _completedTurnsSinceLastAd = 0;
  DateTime? _sessionStartTime;
  DateTime? _lastInterstitialAt;

  /// Ads are shown only to non-premium users. The [SettingsService] flag is
  /// retained as a debug-only override and defaults to true in production.
  bool get adsEnabled =>
      !PremiumService.instance.isPremium && SettingsService.adsEnabled;

  Future<void> initialize() async {
    if (!adsEnabled) return;
    await MobileAds.instance.initialize();
    _loadInterstitial();
  }

  void startGameSession() {
    _sessionStartTime = DateTime.now();
    _completedTurnsSinceLastAd = 0;
  }

  void recordTurnCompleted() {
    _completedTurnsSinceLastAd++;
  }

  void resetTurnCounter() {
    _completedTurnsSinceLastAd = 0;
  }

  bool shouldShowInterstitial() {
    if (!adsEnabled) return false;
    if (_sessionStartTime == null) return false;

    if (_lastInterstitialAt != null) {
      final gap = DateTime.now().difference(_lastInterstitialAt!);
      if (gap.inSeconds < AdConstants.minSecondsBetweenInterstitials) {
        return false;
      }
    }

    final sessionMinutes =
        DateTime.now().difference(_sessionStartTime!).inMinutes;
    final turnThresholdMet =
        _completedTurnsSinceLastAd >= AdConstants.interstitialEveryNTurns;
    final timeThresholdMet =
        sessionMinutes >= AdConstants.interstitialEveryMinutes;

    return turnThresholdMet || timeThresholdMet;
  }

  Future<bool> showInterstitialIfEligible() async {
    if (!shouldShowInterstitial()) return false;

    if (_interstitialAd == null) {
      await _loadInterstitial();
      if (_interstitialAd == null) return false;
    }

    final ad = _interstitialAd!;
    _interstitialAd = null;

    final completer = Completer<bool>();

    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdShowedFullScreenContent: (InterstitialAd _) {
        _lastInterstitialAt = DateTime.now();
        resetTurnCounter();
        AnalyticsService.instance.logEvent('ad_interstitial_shown');
      },
      onAdDismissedFullScreenContent: (InterstitialAd dismissedAd) {
        dismissedAd.dispose();
        _loadInterstitial();
        if (!completer.isCompleted) completer.complete(true);
      },
      onAdFailedToShowFullScreenContent:
          (InterstitialAd failedAd, AdError error) {
        failedAd.dispose();
        AnalyticsService.instance.logEvent('ad_failed', {
          'ad_type': 'interstitial',
          'code': error.code,
          'message': error.message,
        });
        _loadInterstitial();
        if (!completer.isCompleted) completer.complete(false);
      },
    );

    try {
      await ad.show();
    } catch (e) {
      ad.dispose();
      _loadInterstitial();
      return false;
    }

    return completer.future;
  }

  /// Tears down any preloaded ads. Called when the user becomes premium so no
  /// interstitial fires after purchase. Banners dispose themselves via UI.
  Future<void> disposeAds() async {
    _interstitialAd?.dispose();
    _interstitialAd = null;
    _loadingInterstitial = false;
  }

  Future<void> _loadInterstitial() async {
    if (!adsEnabled || _loadingInterstitial || _interstitialAd != null) return;

    _loadingInterstitial = true;
    await InterstitialAd.load(
      adUnitId: AdConstants.interstitialAdUnitId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (InterstitialAd ad) {
          _interstitialAd = ad;
          _loadingInterstitial = false;
        },
        onAdFailedToLoad: (LoadAdError error) {
          _loadingInterstitial = false;
          AnalyticsService.instance.logEvent('ad_failed', {
            'ad_type': 'interstitial',
            'code': error.code,
            'message': error.message,
          });
        },
      ),
    );
  }
}
