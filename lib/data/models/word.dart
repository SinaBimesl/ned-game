/// Difficulty buckets the word bank is split into.
enum Difficulty { easy, medium, hard }

/// A single puzzle: the answer plus the clue shown to the player.
class Word {
  const Word({
    required this.text,
    required this.hint,
    this.difficulty = Difficulty.easy,
  });

  final String text;
  final String hint;
  final Difficulty difficulty;

  /// Answer as upper-case letters, which is how tiles are rendered and
  /// compared throughout the game.
  List<String> get letters => text.toUpperCase().split('');

  int get length => text.length;

  bool matches(String guess) =>
      guess.toUpperCase() == text.toUpperCase();

  @override
  String toString() => 'Word($text)';
}
