import 'package:shared_preferences/shared_preferences.dart';

import '../core/constants/game_constants.dart';

class SettingsService {
  static const _keySound = 'sound_enabled';
  static const _keyVibration = 'vibration_enabled';
  static const _keyDefaultTimer = 'default_timer_seconds';
  static const _keyAdsEnabled = 'ads_enabled';

  static SharedPreferences? _prefs;

  static Future<void> init() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  static bool get soundEnabled => _prefs?.getBool(_keySound) ?? true;
  static bool get vibrationEnabled => _prefs?.getBool(_keyVibration) ?? true;
  static bool get adsEnabled => _prefs?.getBool(_keyAdsEnabled) ?? true;
  static int get defaultTimerSeconds =>
      _prefs?.getInt(_keyDefaultTimer) ?? GameConstants.defaultTimerSeconds;

  static Future<void> setSoundEnabled(bool value) async {
    await init();
    await _prefs!.setBool(_keySound, value);
  }

  static Future<void> setVibrationEnabled(bool value) async {
    await init();
    await _prefs!.setBool(_keyVibration, value);
  }

  static Future<void> setDefaultTimerSeconds(int seconds) async {
    await init();
    await _prefs!.setInt(_keyDefaultTimer, seconds);
  }

  static Future<void> setAdsEnabled(bool value) async {
    await init();
    await _prefs!.setBool(_keyAdsEnabled, value);
  }
}
