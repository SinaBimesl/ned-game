import 'package:flutter_test/flutter_test.dart';
import 'package:ned_word/data/models/vocabulary_word.dart';
import 'package:ned_word/data/words/vocabulary_bank.dart';

void main() {
  group('vocabulary database', () {
    test('every category has at least 20 words', () {
      for (final category in WordCategory.values) {
        expect(
          wordsInCategory(category),
          hasLength(greaterThanOrEqualTo(20)),
          reason: '${category.name} is short',
        );
      }
    });

    test('every category covers all three age levels', () {
      for (final category in WordCategory.values) {
        for (final level in DifficultyLevel.values) {
          expect(
            wordsFor(category, level),
            isNotEmpty,
            reason: 'no ${level.name} words in ${category.name}',
          );
        }
      }
    });

    test('entries are tagged with the category they are filed under', () {
      for (final category in WordCategory.values) {
        for (final word in wordsInCategory(category)) {
          expect(word.category, category, reason: '${word.word} mis-tagged');
        }
      }
    });

    test('words are unique across the whole database', () {
      final all = kAllWords.map((word) => word.word).toList();
      expect(all.toSet(), hasLength(all.length));
    });

    test('asset names and paths follow the convention', () {
      for (final word in kAllWords) {
        expect(word.word, word.word.toLowerCase());
        expect(word.image, '${word.word}.png');
        expect(word.audio, '${word.word}.mp3');
        expect(word.imagePath, 'assets/images/words/${word.word}.png');
        expect(word.audioPath, 'assets/audio/words/${word.word}.mp3');
      }
    });

    test('the flat view holds every category list', () {
      final expected = WordCategory.values
          .map((category) => wordsInCategory(category).length)
          .reduce((a, b) => a + b);
      expect(kAllWords, hasLength(expected));
    });

    test('wordsAtLevel spans categories', () {
      final kidWords = wordsAtLevel(DifficultyLevel.kids);
      expect(
        kidWords.map((word) => word.category).toSet(),
        hasLength(WordCategory.values.length),
      );
    });

    test('enum names round-trip', () {
      expect(difficultyLevelFromName('teens'), DifficultyLevel.teens);
      expect(difficultyLevelFromName('nope'), isNull);
      expect(difficultyLevelFromName(null), isNull);
      expect(wordCategoryFromName('verbs'), WordCategory.verbs);
      expect(wordCategoryFromName('nope'), isNull);
    });
  });

  group('VocabularyWord', () {
    test('matches ignoring case', () {
      const word = VocabularyWord(
        word: 'apple',
        image: 'apple.png',
        audio: 'apple.mp3',
        level: DifficultyLevel.kids,
        category: WordCategory.objects,
      );
      expect(word.matches('APPLE'), isTrue);
      expect(word.matches('apple'), isTrue);
      expect(word.matches('ample'), isFalse);
      expect(word.letters, <String>['A', 'P', 'P', 'L', 'E']);
      expect(word.length, 5);
    });
  });
}
