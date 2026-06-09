import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

import 'audio_setup.dart';
import 'settings_service.dart';

/// Short in-app sound effects. Respects [SettingsService.soundEnabled].
class SfxService {
  SfxService._();

  static const _clickPoolSize = 4;
  static const _clickAsset = 'sounds/click.mp3';

  static final List<AudioPlayer> _clickPlayers =
      List.generate(_clickPoolSize, (_) => AudioPlayer());
  static int _clickPlayerIndex = 0;

  static final AudioPlayer _skipPlayer = AudioPlayer();
  static final AudioPlayer _dingPlayer = AudioPlayer();
  static final AudioPlayer _timerHalfPlayer = AudioPlayer();
  static final AudioPlayer _countdownPlayer = AudioPlayer();
  static final AudioPlayer _countdown321Player = AudioPlayer();
  static final AudioPlayer _timeUpPlayer = AudioPlayer();

  static bool _initialized = false;

  static Future<void> init() async {
    if (_initialized) return;
    _initialized = true;

    final players = [
      ..._clickPlayers,
      _skipPlayer,
      _dingPlayer,
      _timerHalfPlayer,
      _countdownPlayer,
      _countdown321Player,
      _timeUpPlayer,
    ];

    await Future.wait([
      for (final player in players) AudioSetup.applyToPlayer(player),
      for (final player in _clickPlayers)
        player.setSource(AssetSource(_clickAsset)),
      _skipPlayer.setSource(AssetSource('sounds/skip.mp3')),
      _dingPlayer.setSource(AssetSource('sounds/ding.mp3')),
      _timerHalfPlayer.setSource(AssetSource('sounds/timer_half.mp3')),
      _countdownPlayer.setSource(AssetSource('sounds/countdown_tick.mp3')),
      _countdown321Player.setSource(AssetSource('sounds/countdown_321.mp3')),
      _timeUpPlayer.setSource(AssetSource('sounds/time_up.mp3')),
    ]);
  }

  static void playClick() {
    if (!SettingsService.soundEnabled) return;
    if (!_initialized) {
      init().then((_) => playClick());
      return;
    }

    final player = _clickPlayers[_clickPlayerIndex];
    _clickPlayerIndex = (_clickPlayerIndex + 1) % _clickPoolSize;
    _fireOneShot(player, _clickAsset);
  }

  static Future<void> playSkip() =>
      _playOneShot(_skipPlayer, 'sounds/skip.mp3');

  static Future<void> playDing() =>
      _playOneShot(_dingPlayer, 'sounds/ding.mp3');

  static Future<void> playTimerHalf() =>
      _playOneShot(_timerHalfPlayer, 'sounds/timer_half.mp3');

  static Future<void> playCountdownTick() =>
      _playOneShot(_countdownPlayer, 'sounds/countdown_tick.mp3');

  static Future<void> playCountdown321() =>
      _playOneShot(_countdown321Player, 'sounds/countdown_321.mp3');

  static Future<void> playTimeUp() =>
      _playOneShot(_timeUpPlayer, 'sounds/time_up.mp3');

  static Future<void> stopAll() async {
    await Future.wait([
      for (final player in _clickPlayers) player.stop(),
      _skipPlayer.stop(),
      _dingPlayer.stop(),
      _timerHalfPlayer.stop(),
      _countdownPlayer.stop(),
      _countdown321Player.stop(),
      _timeUpPlayer.stop(),
    ]);
  }

  /// Fire-and-forget — used for rapid UI clicks.
  static void _fireOneShot(AudioPlayer player, String asset) {
    player.play(AssetSource(asset)).catchError((Object e, StackTrace st) {
      debugPrint('SfxService._fireOneShot($asset): $e\n$st');
    });
  }

  static Future<void> _playOneShot(AudioPlayer player, String asset) async {
    if (!SettingsService.soundEnabled) return;
    if (!_initialized) await init();
    try {
      await player.stop();
      await player.play(AssetSource(asset));
    } catch (e, st) {
      debugPrint('SfxService._playOneShot($asset): $e\n$st');
    }
  }
}
