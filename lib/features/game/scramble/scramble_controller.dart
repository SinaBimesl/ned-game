import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/audio/audio_service.dart';
import '../../../core/constants/app_constants.dart';
import '../../../data/models/game_mode.dart';
import '../../../data/models/game_status.dart';
import '../../../data/models/round_result.dart';
import '../../../data/models/scramble_state.dart';
import '../../../data/models/vocabulary_word.dart';
import '../../../data/words/word_repository.dart';
import '../../home/progress_controller.dart';
import '../../settings/settings_controller.dart';
import '../game_session.dart';

/// Drives a Word Scramble level: letter selection, scoring, lives and hints.
class ScrambleController extends Notifier<ScrambleState> {
  @override
  ScrambleState build() {
    final category = ref.watch(selectedCategoryProvider);
    final level = ref.watch(ageLevelProvider);
    if (category == null) return const ScrambleState.empty();
    return _newRound(category, level);
  }

  WordRepository get _repo => ref.read(wordRepositoryProvider);

  AudioService get _audio => ref.read(audioServiceProvider);

  ScrambleState _newRound(WordCategory category, DifficultyLevel level) {
    final levelNumber = ref.read(progressControllerProvider).level;
    final words = _repo.wordsForRound(category, level);
    if (words.isEmpty) return const ScrambleState.empty();

    return ScrambleState(
      words: words,
      wordIndex: 0,
      tray: _repo.trayFor(words.first, level: levelNumber),
      selected: const <int>[],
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
      state = const ScrambleState.empty();
      return;
    }
    state = _newRound(category, ref.read(ageLevelProvider));
  }

  /// Taps a tray tile. Ignored once the guess is full or the level has ended.
  void selectTile(int trayIndex) {
    if (state.isEmpty || state.status != GameStatus.playing) return;
    if (trayIndex < 0 || trayIndex >= state.tray.length) return;
    if (state.selected.contains(trayIndex)) return;
    if (state.isGuessComplete) return;

    _audio.playTap();
    state = state.copyWith(
      selected: <int>[...state.selected, trayIndex],
      lastGuessWrong: false,
    );

    if (state.isGuessComplete) _evaluateGuess();
  }

  /// Removes the most recently picked letter.
  void undoLastTile() {
    if (state.isEmpty || state.status != GameStatus.playing) return;
    if (state.selected.isEmpty) return;
    state = state.copyWith(
      selected: state.selected.sublist(0, state.selected.length - 1),
      lastGuessWrong: false,
    );
  }

  void clearSelection() {
    if (state.isEmpty || state.status != GameStatus.playing) return;
    state = state.copyWith(selected: const <int>[], lastGuessWrong: false);
  }

  /// Plays the word's pronunciation, for players who want to hear it again.
  void speakCurrentWord() {
    if (state.isEmpty) return;
    _audio.playWord(state.currentWord);
  }

  /// Spends [AppConstants.hintCost] points to reveal the next correct letter.
  void useHint() {
    if (!state.canUseHint) return;

    final answer = state.currentWord.letters;
    // Keep only the leading letters the player already has right.
    final prefix = <int>[];
    for (final index in state.selected) {
      if (prefix.length >= answer.length) break;
      if (state.tray[index] != answer[prefix.length]) break;
      prefix.add(index);
    }
    if (prefix.length >= answer.length) return;

    final needed = answer[prefix.length];
    var hintIndex = -1;
    for (var i = 0; i < state.tray.length; i++) {
      if (state.tray[i] == needed && !prefix.contains(i)) {
        hintIndex = i;
        break;
      }
    }
    if (hintIndex == -1) return;

    state = state.copyWith(
      selected: <int>[...prefix, hintIndex],
      score: state.score - AppConstants.hintCost,
      lastGuessWrong: false,
    );

    if (state.isGuessComplete) _evaluateGuess();
  }

  /// Advances to the next word, or finishes the level when there is none.
  void nextWord() {
    if (state.isEmpty || state.status != GameStatus.stepSolved) return;

    if (!state.hasNextWord) {
      state = state.copyWith(status: GameStatus.levelComplete);
      _finish(won: true);
      return;
    }

    final nextIndex = state.wordIndex + 1;
    state = state.copyWith(
      wordIndex: nextIndex,
      tray: _repo.trayFor(state.words[nextIndex], level: state.level),
      selected: const <int>[],
      status: GameStatus.playing,
      lastGuessWrong: false,
    );
  }

  void _evaluateGuess() {
    if (state.currentWord.matches(state.guess)) {
      _audio.playCorrect();
      _audio.playWord(state.currentWord);
      state = state.copyWith(
        score: state.score + AppConstants.pointsPerWord,
        status: GameStatus.stepSolved,
        lastGuessWrong: false,
      );
      return;
    }

    _audio.playWrong();
    final lives = state.lives - 1;
    final lost = lives <= 0;
    state = state.copyWith(
      lives: lives,
      selected: const <int>[],
      lastGuessWrong: true,
      status: lost ? GameStatus.gameOver : GameStatus.playing,
    );

    if (lost) _finish(won: false);
  }

  /// Publishes the outcome and saves progress.
  ///
  /// The result is recorded synchronously so the result screen never races the
  /// preferences write, which is fired off in the background.
  void _finish({required bool won}) {
    final progress = ref.read(progressControllerProvider);
    final isNewBest = state.score > progress.highScore;

    ref
        .read(lastRoundResultProvider.notifier)
        .record(
          RoundResult(
            mode: GameMode.scramble,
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

final scrambleControllerProvider =
    NotifierProvider<ScrambleController, ScrambleState>(ScrambleController.new);
