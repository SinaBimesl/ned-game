import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_constants.dart';
import '../../core/constants/app_strings.dart';
import '../../core/router/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/category_style.dart';
import '../../shared/widgets/app_button.dart';
import '../../shared/widgets/stat_chip.dart';
import '../settings/settings_controller.dart';
import 'progress_controller.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progress = ref.watch(progressControllerProvider);
    final level = ref.watch(ageLevelProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppConstants.appName),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_rounded, size: 28),
            tooltip: AppStrings.settings,
            onPressed: () => context.pushNamed(AppRoutes.settings),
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
              Container(
                width: 104,
                height: 104,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: <Color>[AppColors.violet, AppColors.bubblegum],
                  ),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: const Text(
                  'Aa',
                  style: TextStyle(
                    fontSize: 44,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(height: 22),
              Text(
                AppConstants.appName,
                textAlign: TextAlign.center,
                style: theme.textTheme.displaySmall
                    ?.copyWith(fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 8),
              Text(
                AppConstants.tagline,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyLarge
                    ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
              const SizedBox(height: 28),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 10,
                runSpacing: 10,
                children: [
                  StatChip(
                    icon: Icons.flag_rounded,
                    value: '${AppStrings.level} ${progress.level}',
                  ),
                  StatChip(
                    icon: Icons.emoji_events_rounded,
                    value: '${AppStrings.highScore} ${progress.highScore}',
                    color: AppColors.coin,
                  ),
                  StatChip(
                    icon: LevelStyle.icon(level),
                    value: LevelStyle.label(level),
                    color: LevelStyle.color(level),
                  ),
                ],
              ),
              const Spacer(),
              AppButton(
                label: AppStrings.play,
                icon: Icons.play_arrow_rounded,
                onPressed: () => context.pushNamed(AppRoutes.category),
              ),
              const SizedBox(height: 12),
              AppButton(
                label: AppStrings.settings,
                icon: Icons.tune_rounded,
                outlined: true,
                onPressed: () => context.pushNamed(AppRoutes.settings),
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }
}
