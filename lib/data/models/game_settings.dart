import 'vocabulary_word.dart';

class GameSettings {
  const GameSettings({
    this.musicEnabled = false,
    this.soundEnabled = true,
    this.languageCode = 'en',
    this.ageLevel,
  });

  final bool musicEnabled;
  final bool soundEnabled;
  final String languageCode;

  /// Which word pool the player picked on the age screen. Null means they have
  /// not chosen yet, which is what sends them to age selection after the splash.
  final DifficultyLevel? ageLevel;

  bool get hasChosenAge => ageLevel != null;

  /// The pool to draw from, defaulting to the gentlest bucket.
  DifficultyLevel get effectiveLevel => ageLevel ?? DifficultyLevel.kids;

  GameSettings copyWith({
    bool? musicEnabled,
    bool? soundEnabled,
    String? languageCode,
    DifficultyLevel? ageLevel,
  }) {
    return GameSettings(
      musicEnabled: musicEnabled ?? this.musicEnabled,
      soundEnabled: soundEnabled ?? this.soundEnabled,
      languageCode: languageCode ?? this.languageCode,
      ageLevel: ageLevel ?? this.ageLevel,
    );
  }
}
