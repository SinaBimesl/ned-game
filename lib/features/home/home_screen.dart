import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_constants.dart';
import '../../core/constants/app_strings.dart';
import '../../core/theme/app_colors.dart';
import '../../shared/widgets/app_button.dart';
import '../../shared/widgets/stat_chip.dart';
import '../game/game_controller.dart';
import 'progress_controller.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  static const String routePath = '/';
  static const String routeName = 'home';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progress = ref.watch(progressControllerProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppConstants.appName),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            tooltip: AppStrings.settings,
            onPressed: () => context.pushNamed('settings'),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppConstants.pagePadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(),
              Text(
                AppConstants.appName,
                textAlign: TextAlign.center,
                style: theme.textTheme.displaySmall
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 8),
              Text(
                'Spell the word from the clue',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyLarge
                    ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
              const SizedBox(height: 32),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  StatChip(
                    icon: Icons.flag_outlined,
                    value: '${AppStrings.level} ${progress.level}',
                  ),
                  const SizedBox(width: 12),
                  StatChip(
                    icon: Icons.emoji_events_outlined,
                    value: '${AppStrings.highScore} ${progress.highScore}',
                    color: AppColors.coin,
                  ),
                ],
              ),
              const Spacer(),
              AppButton(
                label: AppStrings.play,
                icon: Icons.play_arrow_rounded,
                onPressed: () {
                  ref.read(gameControllerProvider.notifier).startRound();
                  context.pushNamed('game');
                },
              ),
              const SizedBox(height: 12),
              AppButton(
                label: AppStrings.settings,
                icon: Icons.tune_rounded,
                outlined: true,
                onPressed: () => context.pushNamed('settings'),
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }
}
