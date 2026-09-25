import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../data/models/game_state.dart';
import '../../../shared/widgets/letter_tile.dart';

/// The row of slots showing the guess so far, one per letter of the answer.
class AnswerSlots extends StatelessWidget {
  const AnswerSlots({super.key, required this.state});

  final GameState state;

  @override
  Widget build(BuildContext context) {
    final guess = state.guess;
    final solved = state.status == GameStatus.wordSolved ||
        state.status == GameStatus.levelComplete;

    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 8,
      runSpacing: 8,
      children: List.generate(state.currentWord.length, (i) {
        final letter = i < guess.length ? guess[i] : '';
        return LetterTile(
          letter: letter,
          highlight: solved
              ? AppColors.correct
              : (state.lastGuessWrong ? AppColors.wrong : null),
        );
      }),
    );
  }
}
