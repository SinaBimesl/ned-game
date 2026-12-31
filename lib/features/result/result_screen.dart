import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_constants.dart';
import '../../core/constants/app_strings.dart';
import '../../core/router/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/category_style.dart';
import '../../data/models/round_result.dart';
import '../../shared/widgets/app_button.dart';
import '../../shared/widgets/stat_chip.dart';
import '../game/game_launcher.dart';
import '../game/game_session.dart';

/// Scoreboard shown the moment a level ends, win or lose.
class ResultScreen extends ConsumerWidget {
  const ResultScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final result = ref.watch(lastRoundResultProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          result?.won ?? false ? AppStrings.levelComplete : AppStrings.gameOver,
        ),
        automaticallyImplyLeading: false,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppConstants.pagePadding),
          child: result == null
              ? const _NoResult()
              : _ResultBody(result: result),
        ),
      ),
    );
  }
}

class _NoResult extends StatelessWidget {
  const _NoResult();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'No game to show yet',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 20),
          AppButton(
            label: AppStrings.backToHome,
            icon: Icons.home_rounded,
            onPressed: () => context.goNamed(AppRoutes.home),
          ),
        ],
      ),
    );
  }
}

class _ResultBody extends ConsumerWidget {
  const _ResultBody({required this.result});

  final RoundResult result;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final won = result.won;
    final accent = won ? AppColors.correct : AppColors.wrong;

    return Column(
      children: [
        const Spacer(),
        Container(
          width: 116,
          height: 116,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: accent.withValues(alpha: 0.16),
            shape: BoxShape.circle,
          ),
          child: Icon(
            won ? Icons.emoji_events_rounded : Icons.favorite_border_rounded,
            size: 62,
            color: accent,
          ),
        ),
        const SizedBox(height: 20),
        Text(
          won ? AppStrings.niceWork : AppStrings.soClose,
          style: theme.textTheme.headlineMedium,
        ),
        const SizedBox(height: 6),
        Text(
          won
              ? 'You finished level ${result.levelNumber}.'
              : 'You ran out of lives on level ${result.levelNumber}.',
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyLarge?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 22),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Text(
                  '${result.score}',
                  style: theme.textTheme.displaySmall?.copyWith(
                    color: accent,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                Text(
                  AppStrings.score.toUpperCase(),
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 16),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    StatChip(
                      icon: Icons.emoji_events_rounded,
                      value: '${AppStrings.highScore} ${result.bestScore}',
                      color: AppColors.coin,
                    ),
                    StatChip(
                      icon: CategoryStyle.icon(result.category),
                      value: CategoryStyle.label(result.category),
                      color: CategoryStyle.color(result.category),
                    ),
                    StatChip(
                      icon: ModeStyle.icon(result.mode),
                      value: ModeStyle.label(result.mode),
                    ),
                  ],
                ),
                if (result.isNewBest) ...[
                  const SizedBox(height: 14),
                  Text(
                    'New personal best!',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: AppColors.coin,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        const Spacer(),
        if (won)
          AppButton(
            label: AppStrings.continueLabel,
            icon: Icons.arrow_forward_rounded,
            color: AppColors.correct,
            onPressed: () => context.goNamed(AppRoutes.levelComplete),
          )
        else
          AppButton(
            label: AppStrings.playAgain,
            icon: Icons.refresh_rounded,
            onPressed: () => context.goNamed(restartGame(ref, result.mode)),
          ),
        const SizedBox(height: 12),
        AppButton(
          label: AppStrings.backToHome,
          icon: Icons.home_rounded,
          outlined: true,
          onPressed: () => context.goNamed(AppRoutes.home),
        ),
        const SizedBox(height: 8),
      ],
    );
  }
}
