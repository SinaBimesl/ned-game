import 'dart:async';

import 'package:flutter/services.dart' show MissingPluginException;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';

import '../../data/models/vocabulary_word.dart';
import '../speech/speech.dart' as speech;

/// Which player a sound goes to, so effects, speech and music never cut each
/// other off.
enum _Track { effects, speech, music }

/// Thin wrapper over just_audio for short effects, spoken words and music.
///
/// Playback is best-effort and is hardened against two separate failures:
///
/// * A **missing asset** - the normal case while the word recordings are not
///   bundled. The call falls back to [silenceAsset] and audio stays enabled.
/// * A **missing platform implementation** - just_audio has no plugin on every
///   platform, and there it both reports `MissingPluginException` out of band
///   (so a plain try/catch around `setAsset` never sees it) and leaves the
///   returned future hanging forever. Calls therefore run inside a guarded zone
///   with a timeout, and the first such failure latches audio off so later calls
///   return immediately instead of stalling again.
///
/// Either way a caller gets a completed future and never an exception.
class AudioService {
  AudioService();

  static const String silenceAsset = 'assets/audio/silence.wav';
  static const String correctAsset = 'assets/audio/correct.wav';
  static const String wrongAsset = 'assets/audio/wrong.wav';
  static const String tapAsset = 'assets/audio/tap.wav';
  static const String themeAsset = 'assets/audio/theme.mp3';

  /// How long any single platform call may take before it is written off.
  static const Duration callTimeout = Duration(seconds: 8);

  final Map<_Track, AudioPlayer> _players = <_Track, AudioPlayer>{};

  /// Latches true once the platform proves it cannot play audio at all.
  bool _platformUnavailable = false;

  bool soundEnabled = true;
  bool lastSpeechWorked = true;
  bool musicEnabled = true;

  /// Whether audio has been written off for this session.
  bool get isUnavailable => _platformUnavailable;

  Future<void> playCorrect() => _playEffect(correctAsset);

  Future<void> playWrong() => _playEffect(wrongAsset);

  Future<void> playTap() => _playEffect(tapAsset);

  /// Uses device speech, falling back to an optional bundled recording.
  Future<void> playWord(VocabularyWord word) async {
    if (!soundEnabled) return;
    lastSpeechWorked = await speech.speak(word.word);
    if (!lastSpeechWorked) {
      await _playWithFallback(_Track.speech, word.audioPath);
    }
  }

  Future<void> startMusic({String asset = themeAsset}) async {
    if (!musicEnabled) return;
    await _run(_Track.music, (player) async {
      if (player.playing) return;
      await player.setAsset(asset).timeout(callTimeout);
      await player.setVolume(0.10).timeout(callTimeout);
      await player.setLoopMode(LoopMode.all).timeout(callTimeout);
      player.play().ignore();
    });
  }

  Future<void> stopMusic() async {
    final player = _players[_Track.music];
    if (player == null || _platformUnavailable) return;
    await _run(_Track.music, (p) => p.stop().timeout(callTimeout));
  }

  Future<void> dispose() async {
    await speech.stopSpeech();
    for (final player in _players.values) {
      try {
        await player.dispose().timeout(callTimeout);
      } catch (_) {
        // Disposing twice, or on a platform with no plugin, must not throw.
      }
    }
    _players.clear();
  }

  Future<void> _playEffect(String asset) async {
    if (!soundEnabled) return;
    await _playWithFallback(_Track.effects, asset);
  }

  Future<void> _playWithFallback(_Track track, String asset) async {
    if (await _tryPlay(track, asset)) return;
    // The asset was missing; a silent clip still gives callers a clean result.
    await _tryPlay(track, silenceAsset);
  }

  /// Returns whether [asset] actually started. Never throws, never hangs.
  Future<bool> _tryPlay(_Track track, String asset) =>
      _run(track, (player) async {
        await player.stop().timeout(callTimeout);
        await player.setAsset(asset).timeout(callTimeout);
        // Not awaited: this future only completes when the clip finishes, and
        // callers must not be blocked for its full length.
        player.play().ignore();
      });

  /// Runs [action] against [track]'s player inside a guarded zone.
  ///
  /// Returns false when the action failed for any reason. A timeout or a
  /// missing plugin also latches [_platformUnavailable], because those mean no
  /// later call can succeed either.
  Future<bool> _run(
    _Track track,
    Future<void> Function(AudioPlayer player) action,
  ) {
    if (_platformUnavailable) return Future<bool>.value(false);
    final player = _playerFor(track);
    if (player == null) return Future<bool>.value(false);

    final completer = Completer<bool>();
    void finish(bool started) {
      if (!completer.isCompleted) completer.complete(started);
    }

    runZonedGuarded(
      () async {
        try {
          await action(player);
          finish(true);
        } on TimeoutException {
          _platformUnavailable = true;
          finish(false);
        } on MissingPluginException {
          _platformUnavailable = true;
          finish(false);
        } catch (_) {
          // A missing or unreadable asset: the caller can still fall back.
          finish(false);
        }
      },
      (error, stack) {
        // just_audio reports an unimplemented platform from a detached future,
        // which only a zone handler can see.
        if (error is MissingPluginException || error is TimeoutException) {
          _platformUnavailable = true;
        }
        finish(false);
      },
    );

    return completer.future;
  }

  /// Lazily builds the player for [track], or null if construction fails.
  AudioPlayer? _playerFor(_Track track) {
    final existing = _players[track];
    if (existing != null) return existing;
    try {
      final created = AudioPlayer();
      _players[track] = created;
      return created;
    } catch (_) {
      _platformUnavailable = true;
      return null;
    }
  }
}

/// A drop-in [AudioService] that plays nothing, for tests and headless runs.
class SilentAudioService extends AudioService {
  SilentAudioService();

  @override
  Future<void> playCorrect() async {}

  @override
  Future<void> playWrong() async {}

  @override
  Future<void> playTap() async {}

  @override
  Future<void> playWord(VocabularyWord word) async {}

  @override
  Future<void> startMusic({String asset = AudioService.themeAsset}) async {}

  @override
  Future<void> stopMusic() async {}

  @override
  Future<void> dispose() async {
    await speech.stopSpeech();
  }
}

final audioServiceProvider = Provider<AudioService>((ref) {
  final service = AudioService();
  ref.onDispose(service.dispose);
  return service;
});
