import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_constants.dart';
import '../models/vocabulary_word.dart';
import 'vocabulary_bank.dart';

/// Looks up the words available for a category/level pair. Defaults to the
/// bundled database's [wordsFor] but can be swapped out in tests.
typedef WordLookup = List<VocabularyWord> Function(
  WordCategory category,
  DifficultyLevel level,
);

/// Serves puzzles to the games out of the vocabulary database.
class WordRepository {
  WordRepository({WordLookup? lookup, Random? random})
      : _lookup = lookup ?? wordsFor,
        _random = random ?? Random();

  final WordLookup _lookup;
  final Random _random;

  /// Every word filed under [category] at [level].
  List<VocabularyWord> pool(WordCategory category, DifficultyLevel level) =>
      _lookup(category, level);

  /// [count] distinct words for [category] at [level], shuffled.
  ///
  /// Tops up from the neighbouring levels when that bucket alone cannot fill
  /// the round - the adult buckets for objects and verbs are deliberately
  /// small, and a short round would be worse than a slightly mixed one.
  List<VocabularyWord> wordsForRound(
    WordCategory category,
    DifficultyLevel level, {
    int count = AppConstants.wordsPerLevel,
  }) {
    final primary = List<VocabularyWord>.from(_lookup(category, level))
      ..shuffle(_random);
    if (primary.length >= count) return primary.take(count).toList();

    final chosen = List<VocabularyWord>.from(primary);
    final seen = chosen.map((word) => word.word).toSet();
    final filler = <VocabularyWord>[];
    for (final other in DifficultyLevel.values) {
      if (other == level) continue;
      for (final word in _lookup(category, other)) {
        if (seen.add(word.word)) filler.add(word);
      }
    }
    filler.shuffle(_random);
    chosen.addAll(filler.take(count - chosen.length));
    return chosen;
  }

  /// Sets of words for a Word Order level, each set shuffled for display.
  ///
  /// Returns fewer sets than asked for only when the category cannot supply
  /// enough distinct words, which the bundled database always can.
  List<List<VocabularyWord>> orderRoundsFor(
    WordCategory category,
    DifficultyLevel level, {
    int rounds = AppConstants.orderRoundsPerLevel,
    int wordsPerRound = AppConstants.wordsPerOrderRound,
  }) {
    final wanted = rounds * wordsPerRound;
    final drawn = wordsForRound(category, level, count: wanted);
    final sets = <List<VocabularyWord>>[];
    for (var i = 0; i + wordsPerRound <= drawn.length; i += wordsPerRound) {
      sets.add(drawn.sublist(i, i + wordsPerRound));
      if (sets.length == rounds) break;
    }
    return sets;
  }

  /// Decoy letter count, growing slowly with the level number.
  int extraLettersForLevel(int level) {
    var bonus = (level - 1) ~/ AppConstants.levelsPerStep;
    if (bonus < 0) bonus = 0;
    if (bonus > 4) bonus = 4;
    return AppConstants.trayExtraLetters + bonus;
  }

  /// Letter tray for [word]: its own letters plus decoys, all shuffled.
  List<String> trayFor(
    VocabularyWord word, {
    int? extraLetters,
    int level = 1,
  }) {
    const alphabet = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';
    final extras = extraLetters ?? extraLettersForLevel(level);
    final tiles = <String>[...word.letters];
    for (var i = 0; i < extras; i++) {
      tiles.add(alphabet[_random.nextInt(alphabet.length)]);
    }
    return tiles..shuffle(_random);
  }
}

final wordRepositoryProvider = Provider<WordRepository>(
  (ref) => WordRepository(),
);
