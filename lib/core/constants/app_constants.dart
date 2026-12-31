/// App-wide tuning values. Keep gameplay numbers here so balancing does not
/// require touching feature code.
class AppConstants {
  const AppConstants._();

  static const String appName = 'Ned Word';
  static const String tagline = 'Play. Spell. Learn.';

  // Gameplay
  static const int welcomePoints = 20;
  static const int livesPerRound = 3;
  static const int wordsPerLevel = 5;
  static const int orderRoundsPerLevel = 4;
  static const int wordsPerOrderRound = 4;
  static const int pointsPerWord = 10;
  static const int pointsPerOrderRound = 15;
  static const int hintCost = 5;
  static const int trayExtraLetters = 4;

  /// Interval between increases to the spelling tray's decoy count.
  static const int levelsPerStep = 3;

  // Persistence keys
  static const String keyMusicEnabled = 'settings.music_enabled';
  static const String keySoundEnabled = 'settings.sound_enabled';
  static const String keyLanguageCode = 'settings.language_code';
  static const String keyAgeLevel = 'settings.age_level';
  static const String keyHighScore = 'progress.high_score';
  static const String keyLevel = 'progress.level';

  // Layout - generous sizes so young players can hit targets easily.
  static const double pagePadding = 20;
  static const double tileSize = 64;
  static const double minTouchTarget = 64;
  static const double cardRadius = 24;
  static const Duration feedbackDelay = Duration(milliseconds: 550);
  static const Duration splashDelay = Duration(milliseconds: 1500);
}
