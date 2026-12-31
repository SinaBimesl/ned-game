import 'package:material_ui/material_ui.dart';

import '../../data/models/vocabulary_word.dart';

/// Bright, saturated palette. The game is aimed at kids as much as adults, so
/// the colours stay bold rather than muted.
class AppColors {
  const AppColors._();

  static const Color seed = Color(0xFF7344D5);

  static const Color violet = Color(0xFF7344D5);
  static const Color sky = Color(0xFF00B0FF);
  static const Color mint = Color(0xFF00C853);
  static const Color sunshine = Color(0xFFFFC107);
  static const Color tangerine = Color(0xFFFF6D00);
  static const Color coral = Color(0xFFFF5252);
  static const Color bubblegum = Color(0xFFEF5CA1);
  static const Color teal = Color(0xFF00BFA5);

  static const Color correct = mint;
  static const Color wrong = coral;
  static const Color coin = sunshine;

  /// Rotating palette used for word placeholders, so a missing image still
  /// looks deliberate instead of broken.
  static const List<Color> playful = <Color>[
    violet,
    sky,
    mint,
    sunshine,
    tangerine,
    coral,
    bubblegum,
    teal,
  ];

  /// One bold colour per topic, used on category cards and game headers.
  static Color forCategory(WordCategory category) {
    switch (category) {
      case WordCategory.food:
        return const Color(0xFFE66838);
      case WordCategory.travel:
        return const Color(0xFF306EDD);
      case WordCategory.animals:
        return tangerine;
      case WordCategory.numbers:
        return sky;
      case WordCategory.colors:
        return bubblegum;
      case WordCategory.objects:
        return teal;
      case WordCategory.verbs:
        return violet;
    }
  }

  /// Stable colour for [seedText], so the same word always gets the same tile.
  static Color forWord(String seedText) {
    if (seedText.isEmpty) return violet;
    var hash = 0;
    for (final unit in seedText.codeUnits) {
      hash = (hash * 31 + unit) & 0x7fffffff;
    }
    return playful[hash % playful.length];
  }
}
