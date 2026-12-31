import 'package:material_ui/material_ui.dart';

import 'word_art.dart';

import '../../core/constants/app_constants.dart';
import '../../data/models/vocabulary_word.dart';

/// Renders a bundled illustration without revealing the English spelling.
class WordImage extends StatelessWidget {
  const WordImage({
    super.key,
    required this.word,
    this.size = 168,
    this.showWord = true,
  });

  final VocabularyWord word;
  final double size;

  /// Includes the answer in accessibility semantics only after it is revealed.
  final bool showWord;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: showWord ? word.word : 'Word illustration',
      image: true,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppConstants.cardRadius),
        child: SizedBox(
          width: size,
          height: size,
          child: WordArt(word: word, size: size),
        ),
      ),
    );
  }
}
