import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/audio/audio_service.dart';
import '../../core/constants/app_constants.dart';
import '../../data/models/game_state.dart';
import '../../data/words/word_repository.dart';
import '../home/progress_controller.dart';

/// Drives a single round: letter selection, scoring, lives and level flow.
class GameController extends Notifier<GameState> {
  @override
  GameState build() {
    final level = ref.read(progressControllerProvider).level;
    return _newRound(level);
  }

  WordRepository get _repo => ref.read(wordRepositoryProvider);

  AudioService get _audio => ref.read(audioServiceProvider);

  GameState _newRound(int level) {
    final words = _repo.wordsForLevel(level);
    return GameState(
      words: words,
      wordIndex: 0,
      tray: _repo.trayFor(words.first),
      selected: const [],
      lives: AppConstants.livesPerRound,
      score: 0,
      level: level,
      status: GameStatus.playing,
    );
  }

  /// Starts a fresh round. Defaults to the player's current level.
  void startRound({int? level}) {
    state = _newRound(level ?? ref.read(progressControllerProvider).level);
  }

  /// Taps a tray tile. Ignored once the guess is full or the round has ended.
  void selectTile(int trayIndex) {
    if (state.status != GameStatus.playing) return;
    if (state.selected.contains(trayIndex)) return;
    if (state.isGuessComplete) return;

    _audio.playTap();
    final selected = [...state.selected, trayIndex];
    state = state.copyWith(selected: selected, lastGuessWrong: false);

    if (state.isGuessComplete) {
      _evaluateGuess();
    }
  }

  /// Removes the most recently picked letter.
  void undoLastTile() {
    if (state.status != GameStatus.playing || state.selected.isEmpty) return;
    state = state.copyWith(
      selected: state.selected.sublist(0, state.selected.length - 1),
      lastGuessWrong: false,
    );
  }

  void clearSelection() {
    if (state.status != GameStatus.playing) return;
    state = state.copyWith(selected: const [], lastGuessWrong: false);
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
      selected: [...prefix, hintIndex],
      score: state.score - AppConstants.hintCost,
      lastGuessWrong: false,
    );

    if (state.isGuessComplete) {
      _evaluateGuess();
    }
  }

  /// Advances to the next word, or finishes the level when there is none.
  void nextWord() {
    if (state.status != GameStatus.wordSolved) return;

    if (!state.hasNextWord) {
      state = state.copyWith(status: GameStatus.levelComplete);
      _saveProgress(levelCompleted: true);
      return;
    }

    final nextIndex = state.wordIndex + 1;
    state = state.copyWith(
      wordIndex: nextIndex,
      tray: _repo.trayFor(state.words[nextIndex]),
      selected: const [],
      status: GameStatus.playing,
      lastGuessWrong: false,
    );
  }

  void _evaluateGuess() {
    if (state.currentWord.matches(state.guess)) {
      _audio.playCorrect();
      state = state.copyWith(
        score: state.score + AppConstants.pointsPerWord,
        status: GameStatus.wordSolved,
        lastGuessWrong: false,
      );
      return;
    }

    _audio.playWrong();
    final lives = state.lives - 1;
    state = state.copyWith(
      lives: lives,
      selected: const [],
      lastGuessWrong: true,
      status: lives <= 0 ? GameStatus.gameOver : GameStatus.playing,
    );

    if (lives <= 0) {
      _saveProgress(levelCompleted: false);
    }
  }

  void _saveProgress({required bool levelCompleted}) {
    ref.read(progressControllerProvider.notifier).recordRound(
          score: state.score,
          levelCompleted: levelCompleted,
        );
  }
}

final gameControllerProvider =
    NotifierProvider<GameController, GameState>(GameController.new);
