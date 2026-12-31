import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/audio/audio_service.dart';
import '../../../core/constants/app_constants.dart';
import '../../../data/models/game_mode.dart';
import '../../../data/models/game_status.dart';
import '../../../data/models/order_state.dart';
import '../../../data/models/round_result.dart';
import '../../../data/models/vocabulary_word.dart';
import '../../../data/words/word_repository.dart';
import '../../home/progress_controller.dart';
import '../../settings/settings_controller.dart';
import '../game_session.dart';

/// Drives a Word Order level: the player taps each set of words in alphabetical
/// order, losing a life on a wrong tap.
class OrderController extends Notifier<OrderState> {
  @override
  OrderState build() {
    final category = ref.watch(selectedCategoryProvider);
    final level = ref.watch(ageLevelProvider);
    if (category == null) return const OrderState.empty();
    return _newGame(category, level);
  }

  WordRepository get _repo => ref.read(wordRepositoryProvider);

  AudioService get _audio => ref.read(audioServiceProvider);

  OrderState _newGame(WordCategory category, DifficultyLevel level) {
    final levelNumber = ref.read(progressControllerProvider).level;
    final rounds = _repo.orderRoundsFor(category, level);
    if (rounds.isEmpty) return const OrderState.empty();

    return OrderState(
      rounds: rounds,
      roundIndex: 0,
      picked: const <int>[],
      lives: AppConstants.livesPerRound,
      score: AppConstants.welcomePoints,
      level: levelNumber,
      category: category,
      status: GameStatus.playing,
    );
  }

  /// Starts a fresh level with the currently selected category and age bucket.
  void startRound() {
    final category = ref.read(selectedCategoryProvider);
    if (category == null) {
      state = const OrderState.empty();
      return;
    }
    state = _newGame(category, ref.read(ageLevelProvider));
  }

  /// Taps the word at display index [index].
  void pick(int index) {
    if (state.isEmpty || state.status != GameStatus.playing) return;
    if (index < 0 || index >= state.current.length) return;
    if (state.picked.contains(index)) return;

    if (index != state.nextIndex) {
      _audio.playWrong();
      final lives = state.lives - 1;
      final lost = lives <= 0;
      state = state.copyWith(
        lives: lives,
        picked: const <int>[],
        lastPickWrong: true,
        status: lost ? GameStatus.gameOver : GameStatus.playing,
      );
      if (lost) _finish(won: false);
      return;
    }

    _audio.playTap();
    _audio.playWord(state.current[index]);
    state = state.copyWith(
      picked: <int>[...state.picked, index],
      lastPickWrong: false,
    );

    if (state.isRoundComplete) _completeRound();
  }

  /// Spends [AppConstants.hintCost] points to place the next word for you.
  void useHint() {
    if (!state.canUseHint) return;
    final next = state.nextIndex;
    if (next < 0) return;

    state = state.copyWith(
      picked: <int>[...state.picked, next],
      score: state.score - AppConstants.hintCost,
      lastPickWrong: false,
    );

    if (state.isRoundComplete) _completeRound();
  }

  void clearPicks() {
    if (state.isEmpty || state.status != GameStatus.playing) return;
    state = state.copyWith(picked: const <int>[], lastPickWrong: false);
  }

  /// Advances to the next set, or finishes the level when there is none.
  void nextRound() {
    if (state.isEmpty || state.status != GameStatus.stepSolved) return;

    if (!state.hasNextRound) {
      state = state.copyWith(status: GameStatus.levelComplete);
      _finish(won: true);
      return;
    }

    state = state.copyWith(
      roundIndex: state.roundIndex + 1,
      picked: const <int>[],
      status: GameStatus.playing,
      lastPickWrong: false,
    );
  }

  void _completeRound() {
    _audio.playCorrect();
    state = state.copyWith(
      score: state.score + AppConstants.pointsPerOrderRound,
      status: GameStatus.stepSolved,
      lastPickWrong: false,
    );
  }

  /// Publishes the outcome and saves progress. See ScrambleController._finish.
  void _finish({required bool won}) {
    final progress = ref.read(progressControllerProvider);
    final isNewBest = state.score > progress.highScore;

    ref
        .read(lastRoundResultProvider.notifier)
        .record(
          RoundResult(
            mode: GameMode.order,
            category: state.category,
            level: ref.read(ageLevelProvider),
            levelNumber: state.level,
            score: state.score,
            won: won,
            bestScore: isNewBest ? state.score : progress.highScore,
            isNewBest: isNewBest,
          ),
        );

    ref
        .read(progressControllerProvider.notifier)
        .recordRound(score: state.score, levelCompleted: won)
        .ignore();
  }
}

final orderControllerProvider = NotifierProvider<OrderController, OrderState>(
  OrderController.new,
);
