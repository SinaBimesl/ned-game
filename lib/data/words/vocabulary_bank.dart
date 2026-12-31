import 'food_words.dart';
import 'travel_words.dart';
import '../models/vocabulary_word.dart';
import 'animal_words.dart';
import 'color_words.dart';
import 'number_words.dart';
import 'object_words.dart';
import 'verb_words.dart';

/// Entry point for the English vocabulary database: every category list keyed
/// by its [WordCategory]. Add a new category by dropping a data file next to
/// this one and registering it here.
const Map<WordCategory, List<VocabularyWord>> kWordsByCategory =
    <WordCategory, List<VocabularyWord>>{
      WordCategory.animals: kAnimalWords,
      WordCategory.numbers: kNumberWords,
      WordCategory.colors: kColorWords,
      WordCategory.objects: kObjectWords,
      WordCategory.verbs: kVerbWords,
      WordCategory.food: kFoodWords,
      WordCategory.travel: kTravelWords,
    };

/// Flat, read-only view of the whole database. Each entry still knows its own
/// [VocabularyWord.category], so this stays usable for mixed-category rounds.
final List<VocabularyWord> kAllWords = List<VocabularyWord>.unmodifiable(
  kWordsByCategory.values.expand((words) => words),
);

/// Words in [category], or an empty list if nothing is registered for it.
List<VocabularyWord> wordsInCategory(WordCategory category) =>
    kWordsByCategory[category] ?? const <VocabularyWord>[];

/// Words at [level] across every category.
List<VocabularyWord> wordsAtLevel(DifficultyLevel level) =>
    kAllWords.where((word) => word.level == level).toList();

/// Words in [category] narrowed to [level].
List<VocabularyWord> wordsFor(WordCategory category, DifficultyLevel level) =>
    wordsInCategory(category).where((word) => word.level == level).toList();
