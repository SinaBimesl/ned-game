import 'game_mode.dart';
import 'vocabulary_word.dart';

/// What a finished game hands to the result and level-complete screens.
class RoundResult {
  const RoundResult({
    required this.mode,
    required this.category,
    required this.level,
    required this.levelNumber,
    required this.score,
    required this.won,
    required this.bestScore,
    required this.isNewBest,
  });

  final GameMode mode;
  final WordCategory category;
  final DifficultyLevel level;

  /// The level number that was just played.
  final int levelNumber;

  final int score;

  /// Whether the level was finished rather than lost on lives.
  final bool won;

  final int bestScore;
  final bool isNewBest;

  /// The level the player moves on to, which only advances on a win.
  int get nextLevelNumber => won ? levelNumber + 1 : levelNumber;
}
