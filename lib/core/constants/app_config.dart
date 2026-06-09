/// Release-time configuration via `--dart-define`.
///
/// Example release build:
/// ```bash
/// flutter build apk --release \
///   --dart-define=PRIVACY_POLICY_URL=https://yoursite.com/privacy \
///   --dart-define=ADMOB_ANDROID_APP_ID=ca-app-pub-xxx~yyy \
///   --dart-define=ADMOB_IOS_APP_ID=ca-app-pub-xxx~yyy \
///   --dart-define=ADMOB_ANDROID_BANNER_ID=ca-app-pub-xxx/yyy \
///   --dart-define=ADMOB_IOS_BANNER_ID=ca-app-pub-xxx/yyy \
///   --dart-define=ADMOB_ANDROID_INTERSTITIAL_ID=ca-app-pub-xxx/yyy \
///   --dart-define=ADMOB_IOS_INTERSTITIAL_ID=ca-app-pub-xxx/yyy
/// ```
class AppConfig {
  AppConfig._();

  static const String bundleId = 'com.enjoygames.dumdumcharades';

  /// Override before store submission. Empty string hides the in-app link.
  static const String privacyPolicyUrl = String.fromEnvironment(
    'PRIVACY_POLICY_URL',
    defaultValue: '',
  );

  static bool get hasPrivacyPolicyUrl => privacyPolicyUrl.isNotEmpty;
}
