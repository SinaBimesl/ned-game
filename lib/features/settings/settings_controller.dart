import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/audio/audio_service.dart';
import '../../core/constants/app_constants.dart';
import '../../data/models/game_settings.dart';
import '../../data/models/vocabulary_word.dart';

/// Overridden in `main` once SharedPreferences has loaded, so the rest of the
/// app can read preferences synchronously.
final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError('sharedPreferencesProvider not overridden'),
);

class SettingsController extends Notifier<GameSettings> {
  @override
  GameSettings build() {
    final prefs = ref.read(sharedPreferencesProvider);
    final settings = GameSettings(
      musicEnabled: prefs.getBool(AppConstants.keyMusicEnabled) ?? false,
      soundEnabled: prefs.getBool(AppConstants.keySoundEnabled) ?? true,
      languageCode: prefs.getString(AppConstants.keyLanguageCode) ?? 'en',
      ageLevel: difficultyLevelFromName(
        prefs.getString(AppConstants.keyAgeLevel),
      ),
    );
    _applyToAudio(settings);
    return settings;
  }

  Future<void> setMusicEnabled(bool value) async {
    state = state.copyWith(musicEnabled: value);
    _applyToAudio(state);
    final audio = ref.read(audioServiceProvider);
    if (value) {
      await audio.startMusic();
    } else {
      await audio.stopMusic();
    }
    await ref
        .read(sharedPreferencesProvider)
        .setBool(AppConstants.keyMusicEnabled, value);
  }

  Future<void> setSoundEnabled(bool value) async {
    state = state.copyWith(soundEnabled: value);
    _applyToAudio(state);
    await ref
        .read(sharedPreferencesProvider)
        .setBool(AppConstants.keySoundEnabled, value);
  }

  Future<void> setLanguage(String code) async {
    state = state.copyWith(languageCode: code);
    await ref
        .read(sharedPreferencesProvider)
        .setString(AppConstants.keyLanguageCode, code);
  }

  /// Records the age bucket picked on the age screen, which also chooses which
  /// slice of the word database every game draws from.
  Future<void> setAgeLevel(DifficultyLevel level) async {
    state = state.copyWith(ageLevel: level);
    await ref
        .read(sharedPreferencesProvider)
        .setString(AppConstants.keyAgeLevel, level.name);
  }

  void _applyToAudio(GameSettings settings) {
    ref.read(audioServiceProvider)
      ..musicEnabled = settings.musicEnabled
      ..soundEnabled = settings.soundEnabled;
  }
}

final settingsControllerProvider =
    NotifierProvider<SettingsController, GameSettings>(SettingsController.new);

/// The word pool the player picked, defaulting to the gentlest bucket.
final ageLevelProvider = Provider<DifficultyLevel>(
  (ref) => ref.watch(settingsControllerProvider).effectiveLevel,
);
