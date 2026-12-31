/// Audience a word is aimed at, which doubles as the difficulty ramp: [kids]
/// entries are short and concrete, [adults] entries are longer or more
/// abstract.
enum DifficultyLevel { kids, teens, adults }

/// Topic buckets the vocabulary database is split into. Each value has a
/// matching data file in `lib/data/words/`.
enum WordCategory { animals, numbers, colors, objects, verbs, food, travel }

/// A single entry in the English vocabulary database.
///
/// [image] and [audio] hold bare asset file names rather than full paths, so
/// the folder layout lives in one place ([imagePath] / [audioPath]) instead of
/// being repeated across every data file.
class VocabularyWord {
  const VocabularyWord({
    required this.word,
    required this.image,
    required this.audio,
    required this.level,
    required this.category,
  });

  /// Folders the derived asset paths are built from.
  static const String imageDirectory = 'assets/images/words';
  static const String audioDirectory = 'assets/audio/words';

  /// The English word shown to the player.
  final String word;

  /// Picture asset file name, e.g. `cat.png`.
  final String image;

  /// Pronunciation asset file name, e.g. `cat.mp3`.
  final String audio;

  final DifficultyLevel level;
  final WordCategory category;

  /// Full asset path for [image], ready to hand to `Image.asset`.
  String get imagePath => '$imageDirectory/$image';

  /// Full asset path for [audio], ready to hand to `AudioPlayer.setAsset`.
  String get audioPath => '$audioDirectory/$audio';

  /// Letters as upper case, matching how tiles are rendered elsewhere.
  List<String> get letters => word.toUpperCase().split('');

  int get length => word.length;

  bool matches(String guess) => guess.toUpperCase() == word.toUpperCase();

  @override
  String toString() => 'VocabularyWord($word)';
}

/// Parses a [DifficultyLevel] written as [Enum.name], for stored settings.
/// Returns null when [name] is missing or unrecognised.
DifficultyLevel? difficultyLevelFromName(String? name) {
  for (final level in DifficultyLevel.values) {
    if (level.name == name) return level;
  }
  return null;
}

/// Parses a [WordCategory] written as [Enum.name]. Returns null on no match.
WordCategory? wordCategoryFromName(String? name) {
  for (final category in WordCategory.values) {
    if (category.name == name) return category;
  }
  return null;
}
