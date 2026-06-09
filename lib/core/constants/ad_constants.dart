import 'dart:io';

import 'package:flutter/foundation.dart';

/// AdMob identifiers and frequency caps.
///
/// Production IDs are supplied via `--dart-define` at build time.
/// Debug builds always use Google's official test IDs.
/// Also set `admob.app.id` in `android/local.properties` for the native manifest.
class AdConstants {
  AdConstants._();

  // --- Frequency caps ---
  static const interstitialEveryNTurns = 2;
  static const interstitialEveryMinutes = 5;
  static const minSecondsBetweenInterstitials = 90;

  // --- Production IDs (via --dart-define) ---
  static const _prodAndroidAppId = String.fromEnvironment('ADMOB_ANDROID_APP_ID');
  static const _prodIosAppId = String.fromEnvironment('ADMOB_IOS_APP_ID');
  static const _prodAndroidBannerId =
      String.fromEnvironment('ADMOB_ANDROID_BANNER_ID');
  static const _prodIosBannerId = String.fromEnvironment('ADMOB_IOS_BANNER_ID');
  static const _prodAndroidInterstitialId =
      String.fromEnvironment('ADMOB_ANDROID_INTERSTITIAL_ID');
  static const _prodIosInterstitialId =
      String.fromEnvironment('ADMOB_IOS_INTERSTITIAL_ID');

  // --- Google test IDs (safe for development) ---
  static const _testAndroidAppId = 'ca-app-pub-3940256099942544~3347511713';
  static const _testIosAppId = 'ca-app-pub-3940256099942544~1458002511';
  static const _testAndroidBannerId = 'ca-app-pub-3940256099942544/6300978111';
  static const _testIosBannerId = 'ca-app-pub-3940256099942544/2934735716';
  static const _testAndroidInterstitialId =
      'ca-app-pub-3940256099942544/1033173712';
  static const _testIosInterstitialId =
      'ca-app-pub-3940256099942544/4411468910';

  static bool get _useTestAds => kDebugMode;

  static String get appId {
    if (_useTestAds) {
      return Platform.isIOS ? _testIosAppId : _testAndroidAppId;
    }
    final prod = Platform.isIOS ? _prodIosAppId : _prodAndroidAppId;
    if (prod.isEmpty) {
      debugPrint(
        'AdConstants: production AdMob app ID missing. '
        'Pass --dart-define=ADMOB_ANDROID_APP_ID / ADMOB_IOS_APP_ID.',
      );
      return Platform.isIOS ? _testIosAppId : _testAndroidAppId;
    }
    return prod;
  }

  static String get bannerAdUnitId {
    if (_useTestAds) {
      return Platform.isIOS ? _testIosBannerId : _testAndroidBannerId;
    }
    final prod = Platform.isIOS ? _prodIosBannerId : _prodAndroidBannerId;
    return prod.isEmpty
        ? (Platform.isIOS ? _testIosBannerId : _testAndroidBannerId)
        : prod;
  }

  static String get interstitialAdUnitId {
    if (_useTestAds) {
      return Platform.isIOS
          ? _testIosInterstitialId
          : _testAndroidInterstitialId;
    }
    final prod =
        Platform.isIOS ? _prodIosInterstitialId : _prodAndroidInterstitialId;
    return prod.isEmpty
        ? (Platform.isIOS ? _testIosInterstitialId : _testAndroidInterstitialId)
        : prod;
  }
}
