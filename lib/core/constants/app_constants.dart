/// App-wide tuning values. Keep gameplay numbers here so balancing does not
/// require touching feature code.
class AppConstants {
  const AppConstants._();

  static const String appName = 'Ned Word';

  // Gameplay
  static const int livesPerRound = 3;
  static const int wordsPerLevel = 5;
  static const int pointsPerWord = 10;
  static const int hintCost = 5;
  static const int trayExtraLetters = 4;

  // Persistence keys
  static const String keyMusicEnabled = 'settings.music_enabled';
  static const String keySoundEnabled = 'settings.sound_enabled';
  static const String keyLanguageCode = 'settings.language_code';
  static const String keyHighScore = 'progress.high_score';
  static const String keyLevel = 'progress.level';

  // Layout
  static const double pagePadding = 20;
  static const double tileSize = 56;
  static const Duration feedbackDelay = Duration(milliseconds: 600);
}
