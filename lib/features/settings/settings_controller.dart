import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/audio/audio_service.dart';
import '../../core/constants/app_constants.dart';
import '../../data/models/game_settings.dart';

/// Overridden in [main] once SharedPreferences has loaded, so the rest of the
/// app can read preferences synchronously.
final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError('sharedPreferencesProvider not overridden'),
);

class SettingsController extends Notifier<GameSettings> {
  @override
  GameSettings build() {
    final prefs = ref.read(sharedPreferencesProvider);
    final settings = GameSettings(
      musicEnabled: prefs.getBool(AppConstants.keyMusicEnabled) ?? true,
      soundEnabled: prefs.getBool(AppConstants.keySoundEnabled) ?? true,
      languageCode: prefs.getString(AppConstants.keyLanguageCode) ?? 'en',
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

  void _applyToAudio(GameSettings settings) {
    ref.read(audioServiceProvider)
      ..musicEnabled = settings.musicEnabled
      ..soundEnabled = settings.soundEnabled;
  }
}

final settingsControllerProvider =
    NotifierProvider<SettingsController, GameSettings>(SettingsController.new);
