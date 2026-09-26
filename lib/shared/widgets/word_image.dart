import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/category_style.dart';
import '../../data/models/vocabulary_word.dart';

/// Shows a word's picture, falling back to a bold coloured tile when the image
/// asset is missing.
///
/// The artwork for the database is not bundled yet, so the fallback is the
/// normal case rather than an error path: [Image.asset]'s `errorBuilder` keeps a
/// missing file from ever throwing.
class WordImage extends StatelessWidget {
  const WordImage({
    super.key,
    required this.word,
    this.size = 168,
    this.showWord = true,
  });

  final VocabularyWord word;
  final double size;

  /// Whether the placeholder may spell the word out.
  ///
  /// Pass false inside a game where the word is the answer - the tile then
  /// shows the topic icon and a question mark instead of giving it away.
  final bool showWord;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppConstants.cardRadius),
      child: SizedBox(
        width: size,
        height: size,
        child: Image.asset(
          word.imagePath,
          fit: BoxFit.cover,
          // Missing artwork is expected, so this is the normal rendering path.
          errorBuilder: (context, error, stackTrace) => _WordPlaceholder(
            word: word,
            size: size,
            showWord: showWord,
          ),
        ),
      ),
    );
  }
}

/// The coloured box shown in place of missing artwork.
class _WordPlaceholder extends StatelessWidget {
  const _WordPlaceholder({
    required this.word,
    required this.size,
    required this.showWord,
  });

  final VocabularyWord word;
  final double size;
  final bool showWord;

  @override
  Widget build(BuildContext context) {
    final base = AppColors.forWord(word.word);
    final shade = Color.lerp(base, Colors.black, 0.24) ?? base;

    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[base, shade],
        ),
      ),
      child: Center(
        child: Padding(
          padding: EdgeInsets.all(size * 0.08),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                CategoryStyle.icon(word.category),
                size: size * 0.28,
                color: Colors.white,
              ),
              SizedBox(height: size * 0.05),
              if (showWord)
                FittedBox(
                  child: Text(
                    word.word.toUpperCase(),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: size * 0.17,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.5,
                    ),
                  ),
                )
              else
                Text(
                  '?',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: size * 0.24,
                    fontWeight: FontWeight.w900,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
