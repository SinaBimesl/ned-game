import '../../core/constants/app_constants.dart';
import 'game_status.dart';
import 'vocabulary_word.dart';

/// Immutable snapshot of a Word Scramble round. The controller rebuilds this on
/// every move, so nothing here mutates in place.
class ScrambleState {
  const ScrambleState({
    required this.words,
    required this.wordIndex,
    required this.tray,
    required this.selected,
    required this.lives,
    required this.score,
    required this.level,
    required this.category,
    required this.status,
    this.lastGuessWrong = false,
  });

  /// An empty round, used before a category has been chosen.
  const ScrambleState.empty()
      : words = const <VocabularyWord>[],
        wordIndex = 0,
        tray = const <String>[],
        selected = const <int>[],
        lives = AppConstants.livesPerRound,
        score = 0,
        level = 1,
        category = WordCategory.animals,
        status = GameStatus.playing,
        lastGuessWrong = false;

  final List<VocabularyWord> words;
  final int wordIndex;

  /// Letter tiles the player can tap, in display order.
  final List<String> tray;

  /// Indices into [tray] the player has picked, in the order picked.
  final List<int> selected;

  final int lives;
  final int score;

  /// The player's level number, not the age bucket.
  final int level;
  final WordCategory category;
  final GameStatus status;
  final bool lastGuessWrong;

  bool get isEmpty => words.isEmpty;

  VocabularyWord get currentWord => words[wordIndex];

  String get guess => selected.map((i) => tray[i]).join();

  bool get isGuessComplete => guess.length == currentWord.length;

  bool get hasNextWord => wordIndex < words.length - 1;

  int get wordNumber => wordIndex + 1;

  double get progress => words.isEmpty ? 0 : wordNumber / words.length;

  bool get canUseHint =>
      status == GameStatus.playing &&
      !isEmpty &&
      score >= AppConstants.hintCost &&
      !isGuessComplete;

  ScrambleState copyWith({
    List<VocabularyWord>? words,
    int? wordIndex,
    List<String>? tray,
    List<int>? selected,
    int? lives,
    int? score,
    int? level,
    WordCategory? category,
    GameStatus? status,
    bool? lastGuessWrong,
  }) {
    return ScrambleState(
      words: words ?? this.words,
      wordIndex: wordIndex ?? this.wordIndex,
      tray: tray ?? this.tray,
      selected: selected ?? this.selected,
      lives: lives ?? this.lives,
      score: score ?? this.score,
      level: level ?? this.level,
      category: category ?? this.category,
      status: status ?? this.status,
      lastGuessWrong: lastGuessWrong ?? this.lastGuessWrong,
    );
  }
}
