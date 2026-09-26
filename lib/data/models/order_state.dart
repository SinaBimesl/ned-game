import '../../core/constants/app_constants.dart';
import 'game_status.dart';
import 'vocabulary_word.dart';

/// Immutable snapshot of a Word Order round: the player taps the shown words in
/// alphabetical order, one set at a time.
class OrderState {
  const OrderState({
    required this.rounds,
    required this.roundIndex,
    required this.picked,
    required this.lives,
    required this.score,
    required this.level,
    required this.category,
    required this.status,
    this.lastPickWrong = false,
  });

  /// An empty game, used before a category has been chosen.
  const OrderState.empty()
      : rounds = const <List<VocabularyWord>>[],
        roundIndex = 0,
        picked = const <int>[],
        lives = AppConstants.livesPerRound,
        score = 0,
        level = 1,
        category = WordCategory.animals,
        status = GameStatus.playing,
        lastPickWrong = false;

  /// Each entry is one set of words, already in the shuffled display order.
  final List<List<VocabularyWord>> rounds;
  final int roundIndex;

  /// Indices into the current set, in the order the player tapped them.
  final List<int> picked;

  final int lives;
  final int score;
  final int level;
  final WordCategory category;
  final GameStatus status;
  final bool lastPickWrong;

  bool get isEmpty => rounds.isEmpty;

  /// The words on screen right now, in display order.
  List<VocabularyWord> get current => rounds[roundIndex];

  /// The same words in the order they must be tapped.
  List<VocabularyWord> get solution {
    final sorted = List<VocabularyWord>.from(current);
    sorted.sort((a, b) => a.word.compareTo(b.word));
    return sorted;
  }

  /// Display indices in the order they must be tapped.
  List<int> get solutionIndices {
    final order = List<int>.generate(current.length, (i) => i);
    order.sort((a, b) => current[a].word.compareTo(current[b].word));
    return order;
  }

  /// The display index the player has to tap next, or -1 when the set is done.
  int get nextIndex {
    final order = solutionIndices;
    return picked.length >= order.length ? -1 : order[picked.length];
  }

  bool get isRoundComplete => picked.length == current.length;

  bool get hasNextRound => roundIndex < rounds.length - 1;

  int get roundNumber => roundIndex + 1;

  double get progress => rounds.isEmpty ? 0 : roundNumber / rounds.length;

  bool get canUseHint =>
      status == GameStatus.playing &&
      !isEmpty &&
      score >= AppConstants.hintCost &&
      !isRoundComplete;

  OrderState copyWith({
    List<List<VocabularyWord>>? rounds,
    int? roundIndex,
    List<int>? picked,
    int? lives,
    int? score,
    int? level,
    WordCategory? category,
    GameStatus? status,
    bool? lastPickWrong,
  }) {
    return OrderState(
      rounds: rounds ?? this.rounds,
      roundIndex: roundIndex ?? this.roundIndex,
      picked: picked ?? this.picked,
      lives: lives ?? this.lives,
      score: score ?? this.score,
      level: level ?? this.level,
      category: category ?? this.category,
      status: status ?? this.status,
      lastPickWrong: lastPickWrong ?? this.lastPickWrong,
    );
  }
}
