import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:ned_word/core/constants/app_constants.dart';
import 'package:ned_word/data/models/word.dart';
import 'package:ned_word/data/words/word_repository.dart';

void main() {
  final repo = WordRepository(random: Random(42));

  group('WordRepository', () {
    test('ramps difficulty with level', () {
      expect(repo.difficultyForLevel(1), Difficulty.easy);
      expect(repo.difficultyForLevel(4), Difficulty.medium);
      expect(repo.difficultyForLevel(9), Difficulty.hard);
    });

    test('returns a full round of distinct words', () {
      final words = repo.wordsForLevel(1);
      expect(words, hasLength(AppConstants.wordsPerLevel));
      expect(words.map((w) => w.text).toSet(), hasLength(words.length));
    });

    test('tray contains every answer letter plus decoys', () {
      const word = Word(text: 'river', hint: 'flows');
      final tray = repo.trayFor(word);

      expect(tray, hasLength(word.length + AppConstants.trayExtraLetters));
      final remaining = List<String>.from(tray);
      for (final letter in word.letters) {
        expect(remaining.remove(letter), isTrue,
            reason: 'tray is missing $letter');
      }
    });
  });

  group('Word', () {
    test('matches ignoring case', () {
      const word = Word(text: 'apple', hint: 'fruit');
      expect(word.matches('APPLE'), isTrue);
      expect(word.matches('apple'), isTrue);
      expect(word.matches('ample'), isFalse);
    });
  });
}
