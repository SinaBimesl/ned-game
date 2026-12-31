import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_constants.dart';
import '../../core/constants/app_strings.dart';
import '../../core/router/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../shared/widgets/app_button.dart';
import '../../shared/widgets/stat_chip.dart';
import '../game/game_launcher.dart';
import '../game/game_session.dart';
import '../home/progress_controller.dart';

/// Celebration shown after a won level, and the jumping-off point into the next
/// one.
class LevelCompleteScreen extends ConsumerWidget {
  const LevelCompleteScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final result = ref.watch(lastRoundResultProvider);
    final progress = ref.watch(progressControllerProvider);
    final completed = result?.levelNumber ?? progress.level;
    final next = result?.nextLevelNumber ?? progress.level;

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.levelComplete),
        automaticallyImplyLeading: false,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppConstants.pagePadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(),
              TweenAnimationBuilder<double>(
                tween: Tween<double>(begin: 0.6, end: 1),
                duration: const Duration(milliseconds: 600),
                curve: Curves.easeOutBack,
                builder: (context, scale, child) =>
                    Transform.scale(scale: scale, child: child),
                child: const Icon(
                  Icons.celebration_rounded,
                  size: 104,
                  color: AppColors.coin,
                ),
              ),
              const SizedBox(height: 22),
              Text(
                'Level $completed cleared!',
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineMedium,
              ),
              const SizedBox(height: 8),
              Text(
                'Level $next is unlocked. The words get a little trickier from '
                'here.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 24),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 10,
                runSpacing: 10,
                children: [
                  StatChip(
                    icon: Icons.flag_rounded,
                    value: '${AppStrings.level} $next',
                  ),
                  StatChip(
                    icon: Icons.emoji_events_rounded,
                    value: '${AppStrings.highScore} ${progress.highScore}',
                    color: AppColors.coin,
                  ),
                  if (result != null)
                    StatChip(
                      icon: Icons.stars_rounded,
                      value: '${AppStrings.score} ${result.score}',
                      color: AppColors.mint,
                    ),
                ],
              ),
              const Spacer(),
              if (result != null)
                AppButton(
                  label: AppStrings.keepPlaying,
                  icon: Icons.play_arrow_rounded,
                  color: AppColors.correct,
                  onPressed: () =>
                      context.goNamed(restartGame(ref, result.mode)),
                ),
              if (result != null) const SizedBox(height: 12),
              AppButton(
                label: AppStrings.chooseCategory,
                icon: Icons.category_rounded,
                outlined: true,
                onPressed: () => context.goNamed(AppRoutes.category),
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
          ),
        ),
      ),
    );
  }
}
