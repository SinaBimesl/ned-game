import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';

/// Thin wrapper over just_audio for short effects and looping music.
///
/// Playback failures are swallowed on purpose: a missing asset or a busy
/// audio session should never break gameplay.
class AudioService {
  AudioService();

  final AudioPlayer _effects = AudioPlayer();
  final AudioPlayer _music = AudioPlayer();

  bool soundEnabled = true;
  bool musicEnabled = true;

  Future<void> playCorrect() => _playEffect('assets/audio/correct.mp3');

  Future<void> playWrong() => _playEffect('assets/audio/wrong.mp3');

  Future<void> playTap() => _playEffect('assets/audio/tap.mp3');

  Future<void> _playEffect(String asset) async {
    if (!soundEnabled) return;
    try {
      await _effects.setAsset(asset);
      await _effects.play();
    } catch (_) {
      // Asset missing or device busy - ignore.
    }
  }

  Future<void> startMusic({String asset = 'assets/audio/theme.mp3'}) async {
    if (!musicEnabled) return;
    try {
      await _music.setAsset(asset);
      await _music.setLoopMode(LoopMode.all);
      await _music.play();
    } catch (_) {
      // Ignore - music is optional.
    }
  }

  Future<void> stopMusic() async {
    try {
      await _music.stop();
    } catch (_) {
      // Ignore.
    }
  }

  Future<void> dispose() async {
    await _effects.dispose();
    await _music.dispose();
  }
}

final audioServiceProvider = Provider<AudioService>((ref) {
  final service = AudioService();
  ref.onDispose(service.dispose);
  return service;
});
