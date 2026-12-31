import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:ned_word/core/constants/app_constants.dart';
import 'package:ned_word/data/models/vocabulary_word.dart';
import 'package:ned_word/data/words/word_repository.dart';

void main() {
  final repo = WordRepository(random: Random(42));

  group('WordRepository', () {
    test('draws a full round of distinct words', () {
      for (final category in WordCategory.values) {
        for (final level in DifficultyLevel.values) {
          final words = repo.wordsForRound(category, level);
          expect(words, hasLength(AppConstants.wordsPerLevel));
          expect(
            words.map((word) => word.word).toSet(),
            hasLength(words.length),
            reason: 'duplicates for ${category.name}/${level.name}',
          );
        }
      }
    });

    test('prefers the requested level when the bucket is big enough', () {
      final words = repo.wordsForRound(
        WordCategory.animals,
        DifficultyLevel.kids,
      );
      expect(words.every((word) => word.level == DifficultyLevel.kids), isTrue);
    });

    test('tops up from other levels when the bucket is too small', () {
      // Only four adult verbs exist, so a five-word round has to borrow.
      final pool = repo.pool(WordCategory.verbs, DifficultyLevel.adults);
      expect(pool.length, lessThan(AppConstants.wordsPerLevel));

      final words = repo.wordsForRound(
        WordCategory.verbs,
        DifficultyLevel.adults,
      );
      expect(words, hasLength(AppConstants.wordsPerLevel));
      expect(words.map((word) => word.word).toSet(), hasLength(words.length));
      expect(
        words.where((word) => word.level == DifficultyLevel.adults).length,
        pool.length,
      );
    });

    test('ordering sets remain distinct within each selected age pool', () {
      for (final category in WordCategory.values) {
        for (final level in DifficultyLevel.values) {
          final rounds = repo.orderRoundsFor(category, level);
          expect(rounds, hasLength(AppConstants.orderRoundsPerLevel));
          for (final round in rounds) {
            expect(round, hasLength(AppConstants.wordsPerOrderRound));
            expect(
              round.map((word) => word.word).toSet(),
              hasLength(round.length),
            );
            expect(
              round.every((word) => word.level == level),
              isTrue,
              reason: '${category.name}/${level.name} must keep its difficulty',
            );
          }
        }
      }
    });

    test('tray holds every answer letter plus decoys', () {
      const word = VocabularyWord(
        word: 'river',
        image: 'river.png',
        audio: 'river.mp3',
        level: DifficultyLevel.kids,
        category: WordCategory.objects,
      );
      final tray = repo.trayFor(word, extraLetters: 4);

      expect(tray, hasLength(word.length + 4));
      final remaining = List<String>.from(tray);
      for (final letter in word.letters) {
        expect(
          remaining.remove(letter),
          isTrue,
          reason: 'tray is missing $letter',
        );
      }
    });

    test('decoy count grows with the level and then plateaus', () {
      expect(repo.extraLettersForLevel(1), AppConstants.trayExtraLetters);
      expect(
        repo.extraLettersForLevel(1 + AppConstants.levelsPerStep),
        AppConstants.trayExtraLetters + 1,
      );
      expect(repo.extraLettersForLevel(500), AppConstants.trayExtraLetters + 4);
    });

    test('a custom lookup replaces the bundled database', () {
      const only = VocabularyWord(
        word: 'zebra',
        image: 'zebra.png',
        audio: 'zebra.mp3',
        level: DifficultyLevel.kids,
        category: WordCategory.animals,
      );
      final stub = WordRepository(
        lookup: (category, level) => const <VocabularyWord>[only],
        random: Random(1),
      );
      expect(
        stub.wordsForRound(WordCategory.animals, DifficultyLevel.kids),
        <VocabularyWord>[only],
      );
    });
  });
}
