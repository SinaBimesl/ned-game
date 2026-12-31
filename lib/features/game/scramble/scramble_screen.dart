import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/category_style.dart';
import '../../../data/models/game_status.dart';
import '../../../data/models/scramble_state.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/stat_chip.dart';
import '../../../shared/widgets/word_image.dart';
import '../../../shared/widgets/pronunciation_button.dart';
import '../../../data/words/word_meanings.dart';
import '../widgets/answer_slots.dart';
import '../widgets/empty_game_notice.dart';
import '../widgets/game_header.dart';
import '../widgets/letter_tray.dart';
import 'scramble_controller.dart';

/// Word Scramble: spell the pictured word by tapping its shuffled letters.
class ScrambleScreen extends ConsumerWidget {
  const ScrambleScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(scrambleControllerProvider);
    final controller = ref.read(scrambleControllerProvider.notifier);

    // Leave for the result screen as soon as the level ends.
    ref.listen<GameStatus>(
      scrambleControllerProvider.select((state) => state.status),
      (previous, next) {
        if (next == GameStatus.levelComplete || next == GameStatus.gameOver) {
          _goToResult(context);
        }
      },
    );

    final color = state.isEmpty
        ? Theme.of(context).colorScheme.primary
        : CategoryStyle.color(state.category);

    return Scaffold(
      appBar: AppBar(
        title: Text('${AppStrings.level} ${state.level}'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Center(
              child: StatChip(
                icon: Icons.stars_rounded,
                value: '${state.score}',
                color: AppColors.coin,
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: state.isEmpty
            ? const EmptyGameNotice()
            : _ScrambleBody(state: state, controller: controller, color: color),
      ),
    );
  }

  void _goToResult(BuildContext context) {
    // Deferred so navigation never runs while the provider is still notifying.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (context.mounted) context.goNamed(AppRoutes.result);
    });
  }
}

class _ScrambleBody extends StatelessWidget {
  const _ScrambleBody({
    required this.state,
    required this.controller,
    required this.color,
  });

  final ScrambleState state;
  final ScrambleController controller;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final solved = state.status == GameStatus.stepSolved;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppConstants.pagePadding),
      child: Column(
        children: [
          GameHeader(
            lives: state.lives,
            stepLabel: '${state.wordNumber} / ${state.words.length}',
            progress: state.progress,
            color: color,
          ),
          const SizedBox(height: 20),
          // The word itself stays hidden until it is solved, so the picture
          // placeholder cannot give the answer away.
          WordImage(word: state.currentWord, size: 150, showWord: solved),
          const SizedBox(height: 10),
          PronunciationButton(word: state.currentWord),
          if (solved)
            Text(
              wordMeanings[state.currentWord.word] ?? '',
              textDirection: TextDirection.rtl,
              style: theme.textTheme.titleLarge,
            ),
          const SizedBox(height: 6),
          Text(
            solved ? AppStrings.correct : AppStrings.scrambleBlurb,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleMedium?.copyWith(
              color: solved
                  ? AppColors.correct
                  : theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 18),
          AnswerSlots(state: state),
          const SizedBox(height: 26),
          LetterTray(state: state, onTap: controller.selectTile),
          const SizedBox(height: 26),
          if (solved)
            AppButton(
              label: state.hasNextWord
                  ? AppStrings.nextWord
                  : AppStrings.levelComplete,
              icon: Icons.arrow_forward_rounded,
              color: AppColors.correct,
              onPressed: controller.nextWord,
            )
          else
            Row(
              children: [
                Expanded(
                  child: AppButton(
                    label: AppStrings.clear,
                    icon: Icons.backspace_rounded,
                    outlined: true,
                    onPressed: state.selected.isEmpty
                        ? null
                        : controller.clearSelection,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: AppButton(
                    label: '${AppStrings.hint} -${AppConstants.hintCost}',
                    icon: Icons.lightbulb_rounded,
                    color: AppColors.coin,
                    onPressed: state.canUseHint ? controller.useHint : null,
                  ),
                ),
              ],
            ),
          if (!solved && state.lastGuessWrong) ...[
            const SizedBox(height: 14),
            Text(
              AppStrings.tryAgain,
              style: theme.textTheme.titleMedium?.copyWith(
                color: AppColors.wrong,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
