import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ned_word/core/constants/app_constants.dart';
import 'package:ned_word/data/models/game_mode.dart';
import 'package:ned_word/data/models/game_status.dart';
import 'package:ned_word/data/models/vocabulary_word.dart';
import 'package:ned_word/features/game/game_session.dart';
import 'package:ned_word/features/game/order/order_controller.dart';
import 'package:ned_word/features/home/progress_controller.dart';

import 'test_helpers.dart';

/// Taps the current set in the correct alphabetical order.
void solveCurrentSet(ProviderContainer container) {
  final controller = container.read(orderControllerProvider.notifier);
  for (final index in container.read(orderControllerProvider).solutionIndices) {
    controller.pick(index);
  }
}

/// Taps a word that is not the expected next one.
void missCurrentSet(ProviderContainer container) {
  final state = container.read(orderControllerProvider);
  final wrong = state.solutionIndices.last;
  container.read(orderControllerProvider.notifier).pick(wrong);
}

Future<ProviderContainer> startedGame() async {
  final container = await makeContainer();
  container
      .read(selectedCategoryProvider.notifier)
      .select(WordCategory.animals);
  return container;
}

void main() {
  test('stays empty until a category is chosen', () async {
    final container = await makeContainer();
    expect(container.read(orderControllerProvider).isEmpty, isTrue);
  });

  test('deals a level of word sets', () async {
    final container = await startedGame();
    final state = container.read(orderControllerProvider);

    expect(state.isEmpty, isFalse);
    expect(state.rounds, hasLength(AppConstants.orderRoundsPerLevel));
    expect(state.current, hasLength(AppConstants.wordsPerOrderRound));
    expect(state.lives, AppConstants.livesPerRound);
    expect(state.score, AppConstants.welcomePoints);
    expect(state.status, GameStatus.playing);
  });

  test('the solution really is alphabetical', () async {
    final container = await startedGame();
    final state = container.read(orderControllerProvider);
    final words = state.solution.map((word) => word.word).toList();
    final sorted = List<String>.from(words)..sort();
    expect(words, sorted);
  });

  test('tapping in order solves the set and scores', () async {
    final container = await startedGame();
    solveCurrentSet(container);

    final state = container.read(orderControllerProvider);
    expect(state.status, GameStatus.stepSolved);
    expect(
      state.score,
      AppConstants.welcomePoints + AppConstants.pointsPerOrderRound,
    );
    expect(state.picked, hasLength(AppConstants.wordsPerOrderRound));
    expect(state.lives, AppConstants.livesPerRound);
  });

  test('a wrong tap costs a life and resets the set', () async {
    final container = await startedGame();
    final controller = container.read(orderControllerProvider.notifier);

    // Place the first word correctly, then tap the last one out of turn.
    final first = container.read(orderControllerProvider).nextIndex;
    controller.pick(first);
    expect(container.read(orderControllerProvider).picked, hasLength(1));

    missCurrentSet(container);

    final state = container.read(orderControllerProvider);
    expect(state.lives, AppConstants.livesPerRound - 1);
    expect(state.picked, isEmpty);
    expect(state.lastPickWrong, isTrue);
    expect(state.status, GameStatus.playing);
  });

  test('a word cannot be tapped twice', () async {
    final container = await startedGame();
    final controller = container.read(orderControllerProvider.notifier);
    final first = container.read(orderControllerProvider).nextIndex;

    controller.pick(first);
    controller.pick(first);
    expect(container.read(orderControllerProvider).picked, <int>[first]);
  });

  test('nextRound advances to a fresh set', () async {
    final container = await startedGame();
    final controller = container.read(orderControllerProvider.notifier);

    solveCurrentSet(container);
    controller.nextRound();

    final state = container.read(orderControllerProvider);
    expect(state.roundIndex, 1);
    expect(state.picked, isEmpty);
    expect(state.status, GameStatus.playing);
  });

  test('hints cost points and place the next word', () async {
    final container = await startedGame();
    final controller = container.read(orderControllerProvider.notifier);

    expect(container.read(orderControllerProvider).canUseHint, isTrue);

    solveCurrentSet(container);
    controller.nextRound();
    expect(container.read(orderControllerProvider).canUseHint, isTrue);

    final expected = container.read(orderControllerProvider).nextIndex;
    controller.useHint();

    final state = container.read(orderControllerProvider);
    expect(
      state.score,
      AppConstants.welcomePoints +
          AppConstants.pointsPerOrderRound -
          AppConstants.hintCost,
    );
    expect(state.picked, <int>[expected]);
  });

  test('clearing picks keeps lives intact', () async {
    final container = await startedGame();
    final controller = container.read(orderControllerProvider.notifier);

    controller.pick(container.read(orderControllerProvider).nextIndex);
    controller.clearPicks();

    final state = container.read(orderControllerProvider);
    expect(state.picked, isEmpty);
    expect(state.lives, AppConstants.livesPerRound);
  });

  test('finishing every set completes the level and bumps progress', () async {
    final container = await startedGame();
    final controller = container.read(orderControllerProvider.notifier);

    for (var i = 0; i < AppConstants.orderRoundsPerLevel; i++) {
      solveCurrentSet(container);
      controller.nextRound();
    }

    final state = container.read(orderControllerProvider);
    expect(state.status, GameStatus.levelComplete);
    expect(
      state.score,
      AppConstants.welcomePoints +
          AppConstants.orderRoundsPerLevel * AppConstants.pointsPerOrderRound,
    );

    final result = container.read(lastRoundResultProvider);
    expect(result!.won, isTrue);
    expect(result.mode, GameMode.order);
    expect(result.nextLevelNumber, 2);

    await pumpEventQueue();
    expect(container.read(progressControllerProvider).level, 2);
    expect(container.read(progressControllerProvider).highScore, state.score);
  });

  test('running out of lives ends the game', () async {
    final container = await startedGame();

    for (var i = 0; i < AppConstants.livesPerRound; i++) {
      missCurrentSet(container);
    }

    final state = container.read(orderControllerProvider);
    expect(state.lives, 0);
    expect(state.status, GameStatus.gameOver);
    expect(container.read(lastRoundResultProvider)!.won, isFalse);

    await pumpEventQueue();
    expect(container.read(progressControllerProvider).level, 1);
  });
}
