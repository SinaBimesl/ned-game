import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../data/models/game_status.dart';
import '../../../data/models/scramble_state.dart';
import '../../../shared/widgets/letter_tile.dart';

/// The row of slots showing the guess so far, one per letter of the answer.
class AnswerSlots extends StatelessWidget {
  const AnswerSlots({super.key, required this.state});

  final ScrambleState state;

  @override
  Widget build(BuildContext context) {
    if (state.isEmpty) return const SizedBox.shrink();

    final guess = state.guess;
    final solved =
        state.status == GameStatus.stepSolved ||
        state.status == GameStatus.levelComplete;
    final slots = state.currentWord.length;
    final size = slots > 7 ? 46.0 : 60.0;

    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 8,
      runSpacing: 8,
      children: List<Widget>.generate(slots, (i) {
        final letter = i < guess.length ? guess[i] : '';
        return LetterTile(
          letter: letter,
          size: size,
          highlight: solved
              ? AppColors.correct
              : (state.lastGuessWrong ? AppColors.wrong : null),
        );
      }),
    );
  }
}
