import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/game_mode.dart';
import '../../data/models/round_result.dart';
import '../../data/models/vocabulary_word.dart';

/// The topic the player picked on the category screen. Null until they choose,
/// which keeps the game controllers in an empty state.
class SelectedCategory extends Notifier<WordCategory?> {
  @override
  WordCategory? build() => null;

  void select(WordCategory category) => state = category;
}

final selectedCategoryProvider =
    NotifierProvider<SelectedCategory, WordCategory?>(SelectedCategory.new);

/// Which of the two games the category screen will launch.
class SelectedMode extends Notifier<GameMode> {
  @override
  GameMode build() => GameMode.scramble;

  void select(GameMode mode) => state = mode;
}

final selectedModeProvider = NotifierProvider<SelectedMode, GameMode>(
  SelectedMode.new,
);

/// The outcome of the most recently finished game, read by the result and
/// level-complete screens.
class LastRoundResult extends Notifier<RoundResult?> {
  @override
  RoundResult? build() => null;

  void record(RoundResult result) => state = result;

  void clear() => state = null;
}

final lastRoundResultProvider = NotifierProvider<LastRoundResult, RoundResult?>(
  LastRoundResult.new,
);
