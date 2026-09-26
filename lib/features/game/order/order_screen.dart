import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/category_style.dart';
import '../../../data/models/game_status.dart';
import '../../../data/models/order_state.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/stat_chip.dart';
import '../../../shared/widgets/word_chip.dart';
import '../widgets/empty_game_notice.dart';
import '../widgets/game_header.dart';
import 'order_controller.dart';

/// Word Order: tap the shown words in alphabetical order.
class OrderScreen extends ConsumerWidget {
  const OrderScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(orderControllerProvider);
    final controller = ref.read(orderControllerProvider.notifier);

    ref.listen<GameStatus>(
      orderControllerProvider.select((state) => state.status),
      (previous, next) {
        if (next == GameStatus.levelComplete || next == GameStatus.gameOver) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (context.mounted) context.goNamed(AppRoutes.result);
          });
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
            : _OrderBody(
                state: state,
                controller: controller,
                color: color,
              ),
      ),
    );
  }
}

class _OrderBody extends StatelessWidget {
  const _OrderBody({
    required this.state,
    required this.controller,
    required this.color,
  });

  final OrderState state;
  final OrderController controller;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final solved = state.status == GameStatus.stepSolved;
    final words = state.current;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppConstants.pagePadding),
      child: Column(
        children: [
          GameHeader(
            lives: state.lives,
            stepLabel: '${state.roundNumber} / ${state.rounds.length}',
            progress: state.progress,
            color: color,
          ),
          const SizedBox(height: 22),
          Icon(Icons.sort_by_alpha_rounded, size: 46, color: color),
          const SizedBox(height: 10),
          Text(
            solved ? AppStrings.niceWork : AppStrings.orderPrompt,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleLarge?.copyWith(
              color: solved ? AppColors.correct : null,
            ),
          ),
          const SizedBox(height: 22),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 12,
            runSpacing: 12,
            children: List<Widget>.generate(words.length, (i) {
              final slot = state.picked.indexOf(i);
              final chosen = slot >= 0;
              return WordChip(
                label: words[i].word,
                position: chosen ? slot + 1 : null,
                tone: chosen ? AppColors.correct : color,
                dimmed: chosen,
                onTap: state.status == GameStatus.playing && !chosen
                    ? () => controller.pick(i)
                    : null,
              );
            }),
          ),
          const SizedBox(height: 28),
          if (solved)
            AppButton(
              label: state.hasNextRound
                  ? AppStrings.nextRound
                  : AppStrings.levelComplete,
              icon: Icons.arrow_forward_rounded,
              color: AppColors.correct,
              onPressed: controller.nextRound,
            )
          else
            Row(
              children: [
                Expanded(
                  child: AppButton(
                    label: AppStrings.clear,
                    icon: Icons.backspace_rounded,
                    outlined: true,
                    onPressed:
                        state.picked.isEmpty ? null : controller.clearPicks,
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
          if (!solved && state.lastPickWrong) ...[
            const SizedBox(height: 14),
            Text(
              'Wrong order - start this set again',
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium
                  ?.copyWith(color: AppColors.wrong),
            ),
          ],
        ],
      ),
    );
  }
}
