import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_constants.dart';
import '../models/word.dart';
import 'word_bank.dart';

/// Serves puzzles to the game. Difficulty ramps with the level so later levels
/// draw from harder buckets.
class WordRepository {
  WordRepository({List<Word>? words, Random? random})
      : _words = words ?? kWordBank,
        _random = random ?? Random();

  final List<Word> _words;
  final Random _random;

  List<Word> byDifficulty(Difficulty difficulty) =>
      _words.where((w) => w.difficulty == difficulty).toList();

  Difficulty difficultyForLevel(int level) {
    if (level <= 2) return Difficulty.easy;
    if (level <= 5) return Difficulty.medium;
    return Difficulty.hard;
  }

  /// Returns [count] distinct words for [level], shuffled. Falls back to the
  /// full bank when a bucket is too small to fill the round.
  List<Word> wordsForLevel(int level, {int count = AppConstants.wordsPerLevel}) {
    final pool = byDifficulty(difficultyForLevel(level));
    final source = pool.length >= count ? pool : List<Word>.from(_words);
    final shuffled = List<Word>.from(source)..shuffle(_random);
    return shuffled.take(count).toList();
  }

  /// Letter tray for [word]: its own letters plus decoys, all shuffled.
  List<String> trayFor(
    Word word, {
    int extraLetters = AppConstants.trayExtraLetters,
  }) {
    const alphabet = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';
    final tiles = <String>[...word.letters];
    for (var i = 0; i < extraLetters; i++) {
      tiles.add(alphabet[_random.nextInt(alphabet.length)]);
    }
    return tiles..shuffle(_random);
  }
}

final wordRepositoryProvider = Provider<WordRepository>(
  (ref) => WordRepository(),
);
