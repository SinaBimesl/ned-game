import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_constants.dart';
import '../../core/constants/app_strings.dart';
import '../../core/router/app_routes.dart';
import '../../core/theme/category_style.dart';
import '../../data/models/vocabulary_word.dart';
import '../settings/settings_controller.dart';

/// Picks which slice of the word database the player gets: kids, teens or
/// adults. Shown once before the first game, and changeable in settings.
class AgeSelectionScreen extends ConsumerWidget {
  const AgeSelectionScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final current = ref.watch(settingsControllerProvider).ageLevel;

    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.chooseAge)),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppConstants.pagePadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Pick an age group to set the word difficulty.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 20),
              Expanded(
                child: ListView.separated(
                  itemCount: DifficultyLevel.values.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: 14),
                  itemBuilder: (context, index) {
                    final level = DifficultyLevel.values[index];
                    return _AgeCard(
                      level: level,
                      selected: level == current,
                      onTap: () => _choose(context, ref, level),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _choose(
    BuildContext context,
    WidgetRef ref,
    DifficultyLevel level,
  ) async {
    await ref.read(settingsControllerProvider.notifier).setAgeLevel(level);
    if (!context.mounted) return;
    context.goNamed(AppRoutes.home);
  }
}

class _AgeCard extends StatelessWidget {
  const _AgeCard({
    required this.level,
    required this.selected,
    required this.onTap,
  });

  final DifficultyLevel level;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = LevelStyle.color(level);

    return Material(
      color: color.withValues(alpha: selected ? 0.22 : 0.10),
      borderRadius: BorderRadius.circular(AppConstants.cardRadius),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppConstants.cardRadius),
        child: Container(
          constraints: const BoxConstraints(minHeight: 108),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppConstants.cardRadius),
            border: Border.all(
              color: selected ? color : color.withValues(alpha: 0.35),
              width: selected ? 3 : 2,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 64,
                height: 64,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: color,
                  gradient: LinearGradient(
                    colors: [color, Color.lerp(color, Colors.white, .28)!],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: color.withValues(alpha: .25),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Icon(
                  LevelStyle.icon(level),
                  color: Colors.white,
                  size: 34,
                ),
              ),
              const SizedBox(width: 18),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      LevelStyle.label(level),
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      LevelStyle.blurb(level),
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                selected
                    ? Icons.check_circle_rounded
                    : Icons.chevron_right_rounded,
                color: color,
                size: 30,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
