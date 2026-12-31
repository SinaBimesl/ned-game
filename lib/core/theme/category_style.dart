import 'package:material_ui/material_ui.dart';

import '../../data/models/game_mode.dart';
import '../../data/models/vocabulary_word.dart';
import '../constants/app_strings.dart';
import 'app_colors.dart';

/// Display names, icons and colours for the domain enums. Kept out of the data
/// layer so the word database stays free of Flutter imports.
class CategoryStyle {
  const CategoryStyle._();

  static String label(WordCategory category) {
    switch (category) {
      case WordCategory.animals:
        return 'Animals';
      case WordCategory.numbers:
        return 'Numbers';
      case WordCategory.colors:
        return 'Colors';
      case WordCategory.objects:
        return 'Objects';
      case WordCategory.verbs:
        return 'Verbs';
    }
  }

  static IconData icon(WordCategory category) {
    switch (category) {
      case WordCategory.animals:
        return Icons.pets_rounded;
      case WordCategory.numbers:
        return Icons.looks_one_rounded;
      case WordCategory.colors:
        return Icons.palette_rounded;
      case WordCategory.objects:
        return Icons.chair_rounded;
      case WordCategory.verbs:
        return Icons.directions_run_rounded;
    }
  }

  static Color color(WordCategory category) => AppColors.forCategory(category);
}

/// Display strings and colours for the age buckets.
class LevelStyle {
  const LevelStyle._();

  static String label(DifficultyLevel level) {
    switch (level) {
      case DifficultyLevel.kids:
        return AppStrings.kids;
      case DifficultyLevel.teens:
        return AppStrings.teens;
      case DifficultyLevel.adults:
        return AppStrings.adults;
    }
  }

  static String blurb(DifficultyLevel level) {
    switch (level) {
      case DifficultyLevel.kids:
        return AppStrings.kidsBlurb;
      case DifficultyLevel.teens:
        return AppStrings.teensBlurb;
      case DifficultyLevel.adults:
        return AppStrings.adultsBlurb;
    }
  }

  static IconData icon(DifficultyLevel level) {
    switch (level) {
      case DifficultyLevel.kids:
        return Icons.child_care_rounded;
      case DifficultyLevel.teens:
        return Icons.sports_esports_rounded;
      case DifficultyLevel.adults:
        return Icons.school_rounded;
    }
  }

  static Color color(DifficultyLevel level) {
    switch (level) {
      case DifficultyLevel.kids:
        return AppColors.mint;
      case DifficultyLevel.teens:
        return AppColors.sky;
      case DifficultyLevel.adults:
        return AppColors.violet;
    }
  }
}

/// Display strings and icons for the game modes.
class ModeStyle {
  const ModeStyle._();

  static String label(GameMode mode) {
    switch (mode) {
      case GameMode.scramble:
        return AppStrings.scrambleName;
      case GameMode.order:
        return AppStrings.orderName;
    }
  }

  static String blurb(GameMode mode) {
    switch (mode) {
      case GameMode.scramble:
        return AppStrings.scrambleBlurb;
      case GameMode.order:
        return AppStrings.orderBlurb;
    }
  }

  static IconData icon(GameMode mode) {
    switch (mode) {
      case GameMode.scramble:
        return Icons.shuffle_rounded;
      case GameMode.order:
        return Icons.sort_by_alpha_rounded;
    }
  }
}
