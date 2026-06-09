import 'package:audioplayers/audioplayers.dart';

/// Shared audio-session config so BGM and SFX can play together.
class AudioSetup {
  AudioSetup._();

  static AudioContext get mixWithOthers => AudioContextConfig(
        focus: AudioContextConfigFocus.mixWithOthers,
      ).build();

  static Future<void> configureGlobal() async {
    await AudioPlayer.global.setAudioContext(mixWithOthers);
  }

  static Future<void> applyToPlayer(AudioPlayer player) async {
    await player.setAudioContext(mixWithOthers);
  }
}
