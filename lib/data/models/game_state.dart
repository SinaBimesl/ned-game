import '../../core/constants/app_constants.dart';
import 'word.dart';

enum GameStatus { playing, wordSolved, levelComplete, gameOver }

/// Immutable snapshot of a round. The controller rebuilds this on every move,
/// so nothing here mutates in place.
class GameState {
  const GameState({
    required this.words,
    required this.wordIndex,
    required this.tray,
    required this.selected,
    required this.lives,
    required this.score,
    required this.level,
    required this.status,
    this.lastGuessWrong = false,
  });

  final List<Word> words;
  final int wordIndex;

  /// Letter tiles the player can tap, in display order.
  final List<String> tray;

  /// Indices into [tray] the player has picked, in the order picked.
  final List<int> selected;

  final int lives;
  final int score;
  final int level;
  final GameStatus status;
  final bool lastGuessWrong;

  Word get currentWord => words[wordIndex];

  String get guess => selected.map((i) => tray[i]).join();

  bool get isGuessComplete => guess.length == currentWord.length;

  bool get hasNextWord => wordIndex < words.length - 1;

  int get wordNumber => wordIndex + 1;

  double get progress => words.isEmpty ? 0 : wordNumber / words.length;

  bool get canUseHint =>
      status == GameStatus.playing && score >= AppConstants.hintCost;

  GameState copyWith({
    List<Word>? words,
    int? wordIndex,
    List<String>? tray,
    List<int>? selected,
    int? lives,
    int? score,
    int? level,
    GameStatus? status,
    bool? lastGuessWrong,
  }) {
    return GameState(
      words: words ?? this.words,
      wordIndex: wordIndex ?? this.wordIndex,
      tray: tray ?? this.tray,
      selected: selected ?? this.selected,
      lives: lives ?? this.lives,
      score: score ?? this.score,
      level: level ?? this.level,
      status: status ?? this.status,
      lastGuessWrong: lastGuessWrong ?? this.lastGuessWrong,
    );
  }
}
