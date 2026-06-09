import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

import 'audio_setup.dart';
import 'settings_service.dart';

/// Looping lobby background music. Paused during active gameplay.
class MusicService {
  MusicService._();

  static final AudioPlayer _player = AudioPlayer();
  static bool _gameplayActive = false;
  static bool _appInForeground = true;
  static bool _initialized = false;

  static bool get gameplayActive => _gameplayActive;

  static Future<void> init() async {
    if (_initialized) return;
    _initialized = true;
    await AudioSetup.applyToPlayer(_player);
    await _player.setReleaseMode(ReleaseMode.loop);
    await _player.setVolume(0.35);
    await _player.setSource(AssetSource('sounds/bgm.mp3'));
  }

  static Future<void> playIfAllowed() async {
    if (!_initialized) await init();
    if (!SettingsService.soundEnabled || _gameplayActive || !_appInForeground) {
      return;
    }
    try {
      final state = _player.state;
      if (state == PlayerState.playing) return;
      await _player.resume();
      if (state != PlayerState.paused) {
        await _player.play(AssetSource('sounds/bgm.mp3'));
      }
    } catch (e, st) {
      debugPrint('MusicService.playIfAllowed: $e\n$st');
    }
  }

  static Future<void> pause() async {
    try {
      await _player.pause();
    } catch (e, st) {
      debugPrint('MusicService.pause: $e\n$st');
    }
  }

  static Future<void> stop() async {
    try {
      await _player.stop();
    } catch (e, st) {
      debugPrint('MusicService.stop: $e\n$st');
    }
  }

  static Future<void> setGameplayActive(bool active) async {
    _gameplayActive = active;
    if (active) {
      await pause();
    } else {
      await playIfAllowed();
    }
  }

  static Future<void> onSoundSettingChanged(bool enabled) async {
    if (enabled) {
      await playIfAllowed();
    } else {
      await stop();
    }
  }

  static Future<void> onAppLifecycleChanged(bool inForeground) async {
    _appInForeground = inForeground;
    if (inForeground) {
      await playIfAllowed();
    } else {
      await pause();
    }
  }
}
