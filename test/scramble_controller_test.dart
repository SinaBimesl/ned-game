import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ned_word/core/constants/app_constants.dart';
import 'package:ned_word/data/models/game_mode.dart';
import 'package:ned_word/data/models/game_status.dart';
import 'package:ned_word/data/models/vocabulary_word.dart';
import 'package:ned_word/features/game/game_session.dart';
import 'package:ned_word/features/game/scramble/scramble_controller.dart';
import 'package:ned_word/features/home/progress_controller.dart';

import 'test_helpers.dart';

/// Taps the letters that spell the current answer.
void solveCurrentWord(ProviderContainer container) {
  final controller = container.read(scrambleControllerProvider.notifier);
  for (final index in correctPicks(
    container.read(scrambleControllerProvider),
  )) {
    controller.selectTile(index);
  }
}

/// Submits a full but wrong guess.
void missCurrentWord(ProviderContainer container) {
  final controller = container.read(scrambleControllerProvider.notifier);
  for (final index in wrongPicks(container.read(scrambleControllerProvider))) {
    controller.selectTile(index);
  }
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
    expect(container.read(scrambleControllerProvider).isEmpty, isTrue);
  });

  test('deals a level when a category is chosen', () async {
    final container = await startedGame();
    final state = container.read(scrambleControllerProvider);

    expect(state.isEmpty, isFalse);
    expect(state.words, hasLength(AppConstants.wordsPerLevel));
    expect(state.lives, AppConstants.livesPerRound);
    expect(state.score, AppConstants.welcomePoints);
    expect(state.level, 1);
    expect(state.status, GameStatus.playing);
    expect(state.category, WordCategory.animals);
  });

  test('a correct guess scores and solves the step', () async {
    final container = await startedGame();
    solveCurrentWord(container);

    final state = container.read(scrambleControllerProvider);
    expect(state.status, GameStatus.stepSolved);
    expect(
      state.score,
      AppConstants.welcomePoints + AppConstants.pointsPerWord,
    );
    expect(state.lives, AppConstants.livesPerRound);
  });

  test('nextWord advances and re-deals the tray', () async {
    final container = await startedGame();
    final controller = container.read(scrambleControllerProvider.notifier);
    solveCurrentWord(container);
    controller.nextWord();

    final state = container.read(scrambleControllerProvider);
    expect(state.wordIndex, 1);
    expect(state.selected, isEmpty);
    expect(state.status, GameStatus.playing);
  });

  test('a wrong guess costs a life and clears the slots', () async {
    final container = await startedGame();
    missCurrentWord(container);

    final state = container.read(scrambleControllerProvider);
    expect(state.lives, AppConstants.livesPerRound - 1);
    expect(state.selected, isEmpty);
    expect(state.lastGuessWrong, isTrue);
    expect(state.status, GameStatus.playing);
    expect(state.score, AppConstants.welcomePoints);
  });

  test('undo and clear only affect the current guess', () async {
    final container = await startedGame();
    final controller = container.read(scrambleControllerProvider.notifier);

    controller.selectTile(0);
    controller.selectTile(1);
    expect(container.read(scrambleControllerProvider).selected, hasLength(2));

    controller.undoLastTile();
    expect(container.read(scrambleControllerProvider).selected, hasLength(1));

    controller.clearSelection();
    expect(container.read(scrambleControllerProvider).selected, isEmpty);
  });

  test('the same tile cannot be used twice', () async {
    final container = await startedGame();
    final controller = container.read(scrambleControllerProvider.notifier);

    controller.selectTile(0);
    controller.selectTile(0);
    expect(container.read(scrambleControllerProvider).selected, <int>[0]);
  });

  test('hints cost points and reveal the next correct letter', () async {
    final container = await startedGame();
    final controller = container.read(scrambleControllerProvider.notifier);

    // Welcome points make the first hint affordable.
    expect(container.read(scrambleControllerProvider).canUseHint, isTrue);

    solveCurrentWord(container);
    controller.nextWord();
    expect(container.read(scrambleControllerProvider).canUseHint, isTrue);

    controller.useHint();
    final state = container.read(scrambleControllerProvider);
    expect(
      state.score,
      AppConstants.welcomePoints +
          AppConstants.pointsPerWord -
          AppConstants.hintCost,
    );
    expect(state.selected, hasLength(1));
    expect(state.guess, state.currentWord.letters.first);
  });

  test('finishing every word completes the level and bumps progress', () async {
    final container = await startedGame();
    final controller = container.read(scrambleControllerProvider.notifier);

    for (var i = 0; i < AppConstants.wordsPerLevel; i++) {
      solveCurrentWord(container);
      controller.nextWord();
    }

    final state = container.read(scrambleControllerProvider);
    expect(state.status, GameStatus.levelComplete);
    expect(
      state.score,
      AppConstants.welcomePoints +
          AppConstants.wordsPerLevel * AppConstants.pointsPerWord,
    );

    final result = container.read(lastRoundResultProvider);
    expect(result, isNotNull);
    expect(result!.won, isTrue);
    expect(result.mode, GameMode.scramble);
    expect(result.levelNumber, 1);
    expect(result.nextLevelNumber, 2);
    expect(result.isNewBest, isTrue);
    expect(result.score, state.score);

    await pumpEventQueue();
    final progress = container.read(progressControllerProvider);
    expect(progress.level, 2);
    expect(progress.highScore, state.score);
  });

  test('running out of lives ends the game without advancing', () async {
    final container = await startedGame();

    for (var i = 0; i < AppConstants.livesPerRound; i++) {
      missCurrentWord(container);
    }

    final state = container.read(scrambleControllerProvider);
    expect(state.lives, 0);
    expect(state.status, GameStatus.gameOver);

    final result = container.read(lastRoundResultProvider);
    expect(result!.won, isFalse);
    expect(result.nextLevelNumber, 1);

    await pumpEventQueue();
    expect(container.read(progressControllerProvider).level, 1);
  });

  test('moves are ignored once the game is over', () async {
    final container = await startedGame();
    final controller = container.read(scrambleControllerProvider.notifier);

    for (var i = 0; i < AppConstants.livesPerRound; i++) {
      missCurrentWord(container);
    }
    final ended = container.read(scrambleControllerProvider);

    controller.selectTile(0);
    controller.useHint();
    controller.nextWord();

    final after = container.read(scrambleControllerProvider);
    expect(after.status, ended.status);
    expect(after.selected, isEmpty);
    expect(after.score, ended.score);
  });

  test('startRound deals a fresh level at the stored level number', () async {
    final container = await makeContainer(
      prefs: <String, Object>{AppConstants.keyLevel: 4},
    );
    container
        .read(selectedCategoryProvider.notifier)
        .select(WordCategory.verbs);

    container.read(scrambleControllerProvider.notifier).startRound();
    final state = container.read(scrambleControllerProvider);

    expect(state.level, 4);
    expect(state.score, AppConstants.welcomePoints);
    expect(state.lives, AppConstants.livesPerRound);
    expect(state.words, hasLength(AppConstants.wordsPerLevel));
  });
}
