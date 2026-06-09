# Dumb Charades — Launch Checklist

## Firebase (when ready)

1. Run `flutterfire configure` in the project root.
2. Add `firebase_core`, `firebase_analytics`, and `firebase_crashlytics` to `pubspec.yaml`.
3. Initialize Firebase in `main.dart` before `runApp`.
4. Route `AnalyticsService` events to `FirebaseAnalytics.instance.logEvent`.

Until Firebase is configured, analytics log to the console in debug builds via `AnalyticsService`.

## App identity & signing

- Bundle ID: `com.enjoygames.dumdumcharades` (Android `applicationId` + iOS `PRODUCT_BUNDLE_IDENTIFIER`).
- Android release signing: copy [`android/key.properties.example`](../../android/key.properties.example) to `android/key.properties`, generate an upload keystore, and build with `flutter build appbundle --release`.
- iOS: configure signing in Xcode with your Apple Developer team.

## Privacy

- Publish a privacy policy covering local settings, analytics, crash reporting, and **AdMob advertising** (Google may collect device/ad identifiers).
- Pass your live URL at build time so Settings shows the in-app link:
  `--dart-define=PRIVACY_POLICY_URL=https://yoursite.com/privacy`
- Complete App Store and Google Play privacy questionnaires accurately.
- Declare ads in Google Play Console; complete App Store privacy nutrition labels for third-party advertising.

## In-app purchase (remove ads)

1. Create a **non-consumable** product with ID `premium_ad_free` in Google Play Console and App Store Connect (must match [`lib/core/constants/iap_constants.dart`](../../lib/core/constants/iap_constants.dart)).
2. Test purchase and restore flows on physical devices with sandbox/test accounts.

## AdMob (before production release)

1. Create an AdMob account and register Android + iOS apps at https://admob.google.com/
2. Create **Banner** and **Interstitial** ad units for each platform.
3. Set production IDs via `--dart-define` (see [`lib/core/constants/app_config.dart`](../../lib/core/constants/app_config.dart)):
   - `ADMOB_ANDROID_APP_ID`, `ADMOB_IOS_APP_ID`
   - `ADMOB_ANDROID_BANNER_ID`, `ADMOB_IOS_BANNER_ID`
   - `ADMOB_ANDROID_INTERSTITIAL_ID`, `ADMOB_IOS_INTERSTITIAL_ID`
4. Set `admob.app.id=ca-app-pub-...` in `android/local.properties` for the native Android manifest placeholder.
5. Set `ADMOB_APP_ID=ca-app-pub-...` in [`ios/Flutter/Release.xcconfig`](../../ios/Flutter/Release.xcconfig) for iOS.
6. Debug builds use Google test ad unit IDs automatically (`kDebugMode`).
7. Verify interstitial frequency caps: every 2 turns OR 5 minutes, minimum 90s between ads.

### Example production build

```bash
flutter build appbundle --release \
  --dart-define=PRIVACY_POLICY_URL=https://yoursite.com/privacy \
  --dart-define=ADMOB_ANDROID_APP_ID=ca-app-pub-xxx~yyy \
  --dart-define=ADMOB_ANDROID_BANNER_ID=ca-app-pub-xxx/yyy \
  --dart-define=ADMOB_ANDROID_INTERSTITIAL_ID=ca-app-pub-xxx/yyy
```

## Catalogue scale (PRD)

- Target 50–100 movies per MVP category before public launch.
- Current bundled catalogue: ~100 titles across languages.

## QA

- [ ] Full flow: Splash → Home → Setup → Reveal (START / STOP / NEXT loops on same screen)
- [ ] No-time-limit mode
- [ ] Regenerate dedupe with multiple matches
- [ ] Empty filter message
- [ ] Timer background/resume on physical device
- [ ] Offline play (no network, fallback poster)
- [ ] Banner ads visible on Home, Setup, How-to, Settings, and Movie Reveal screens
- [ ] Interstitial ad after 2 completed turns (on NEXT TURN tap) or 5+ min session
