import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_constants.dart';
import '../../core/constants/app_strings.dart';
import '../../core/theme/app_colors.dart';
import '../../data/models/game_state.dart';
import '../../shared/widgets/app_button.dart';
import '../../shared/widgets/stat_chip.dart';
import 'game_controller.dart';
import 'widgets/answer_slots.dart';
import 'widgets/letter_tray.dart';
import 'widgets/round_over_panel.dart';

class GameScreen extends ConsumerWidget {
  const GameScreen({super.key});

  static const String routePath = '/game';
  static const String routeName = 'game';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(gameControllerProvider);
    final controller = ref.read(gameControllerProvider.notifier);
    final theme = Theme.of(context);

    final roundOver = state.status == GameStatus.levelComplete ||
        state.status == GameStatus.gameOver;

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
        child: Padding(
          padding: const EdgeInsets.all(AppConstants.pagePadding),
          child: roundOver
              ? Center(
                  child: RoundOverPanel(
                    won: state.status == GameStatus.levelComplete,
                    score: state.score,
                    onPlayAgain: controller.startRound,
                    onHome: () => context.goNamed('home'),
                  ),
                )
              : Column(
                  children: [
                    _Header(state: state),
                    const SizedBox(height: 24),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Text(
                          state.currentWord.hint,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.titleMedium,
                        ),
                      ),
                    ),
                    const SizedBox(height: 28),
                    AnswerSlots(state: state),
                    const SizedBox(height: 32),
                    LetterTray(state: state, onTap: controller.selectTile),
                    const Spacer(),
                    if (state.status == GameStatus.wordSolved)
                      AppButton(
                        label: state.hasNextWord
                            ? AppStrings.nextWord
                            : AppStrings.levelComplete,
                        icon: Icons.arrow_forward_rounded,
                        onPressed: controller.nextWord,
                      )
                    else
                      Row(
                        children: [
                          Expanded(
                            child: AppButton(
                              label: AppStrings.clear,
                              icon: Icons.backspace_outlined,
                              outlined: true,
                              onPressed: state.selected.isEmpty
                                  ? null
                                  : controller.clearSelection,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: AppButton(
                              label:
                                  '${AppStrings.hint} (-${AppConstants.hintCost})',
                              icon: Icons.lightbulb_outline,
                              onPressed:
                                  state.canUseHint ? controller.useHint : null,
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.state});

  final GameState state;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            StatChip(
              icon: Icons.favorite,
              value: '${state.lives}',
              color: AppColors.wrong,
            ),
            Text('${state.wordNumber} / ${state.words.length}'),
          ],
        ),
        const SizedBox(height: 12),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: LinearProgressIndicator(
            value: state.progress,
            minHeight: 8,
          ),
        ),
      ],
    );
  }
}
