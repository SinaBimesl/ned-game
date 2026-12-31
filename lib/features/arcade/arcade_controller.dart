import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/audio/audio_service.dart';
import '../../data/models/vocabulary_word.dart';
import '../../data/words/vocabulary_bank.dart';
import '../home/progress_controller.dart';
import '../settings/settings_controller.dart';

enum Challenge { picture, listening, meaning }

class ArcadeState {
  const ArcadeState({
    this.words = const [],
    this.options = const [],
    this.index = 0,
    this.score = 20,
    this.lives = 3,
    this.streak = 0,
    this.solved = false,
    this.finished = false,
    this.wrong = const {},
    this.mode = Challenge.picture,
  });
  final List<VocabularyWord> words, options;
  final int index, score, lives, streak;
  final bool solved, finished;
  final Set<String> wrong;
  final Challenge mode;
  VocabularyWord get current => words[index];
  ArcadeState copy({
    List<VocabularyWord>? options,
    int? index,
    int? score,
    int? lives,
    int? streak,
    bool? solved,
    bool? finished,
    Set<String>? wrong,
  }) => ArcadeState(
    words: words,
    options: options ?? this.options,
    index: index ?? this.index,
    score: score ?? this.score,
    lives: lives ?? this.lives,
    streak: streak ?? this.streak,
    solved: solved ?? this.solved,
    finished: finished ?? this.finished,
    wrong: wrong ?? this.wrong,
    mode: mode,
  );
}

class ArcadeController extends Notifier<ArcadeState> {
  final _random = Random();
  List<VocabularyWord> _pool = [];
  int _choices = 3;
  @override
  ArcadeState build() => const ArcadeState();
  void start(Challenge mode, WordCategory category) {
    final age = ref.read(ageLevelProvider);
    final level = ref.read(progressControllerProvider).level;
    _pool = wordsFor(category, age);
    final count = level >= 8
        ? 10
        : level >= 4
        ? 7
        : 5;
    _choices = level >= 4 || age != DifficultyLevel.kids ? 4 : 3;
    final words = [..._pool]..shuffle(_random);
    final selected = words.take(count).toList();
    if (selected.isEmpty) return;
    state = ArcadeState(
      words: selected,
      mode: mode,
      options: _options(selected.first),
    );
    ref.read(audioServiceProvider).startMusic();
  }

  List<VocabularyWord> _options(VocabularyWord word) {
    final other = _pool.where((w) => w.word != word.word).toList()
      ..shuffle(_random);
    return [word, ...other.take(_choices - 1)]..shuffle(_random);
  }

  void answer(String answer) {
    if (state.words.isEmpty ||
        state.finished ||
        state.solved ||
        state.wrong.contains(answer)) {
      return;
    }
    if (!state.options.any((w) => w.word == answer)) return;
    final audio = ref.read(audioServiceProvider);
    if (answer == state.current.word) {
      final streak = state.streak + 1;
      state = state.copy(
        solved: true,
        score: state.score + 10 + (streak % 3 == 0 ? 5 : 0),
        streak: streak,
      );
      audio.playCorrect();
      audio.playWord(state.current);
    } else {
      final lives = state.lives - 1;
      state = state.copy(
        lives: lives,
        streak: 0,
        wrong: {...state.wrong, answer},
      );
      audio.playWrong();
      if (lives == 0) _finish(false);
    }
  }

  void next() {
    if (!state.solved || state.finished) return;
    if (state.index + 1 == state.words.length) {
      _finish(true);
      return;
    }
    final index = state.index + 1;
    state = state.copy(
      index: index,
      options: _options(state.words[index]),
      solved: false,
      wrong: {},
    );
  }

  void _finish(bool won) {
    state = state.copy(finished: true);
    ref
        .read(progressControllerProvider.notifier)
        .recordRound(score: state.score, levelCompleted: won)
        .ignore();
  }
}

final arcadeProvider = NotifierProvider<ArcadeController, ArcadeState>(
  ArcadeController.new,
);
