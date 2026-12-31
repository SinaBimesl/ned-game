import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_constants.dart';
import '../../core/constants/app_strings.dart';
import '../../core/router/app_routes.dart';
import '../../core/theme/category_style.dart';
import '../../data/models/game_mode.dart';
import '../../data/models/vocabulary_word.dart';
import '../../data/words/word_repository.dart';
import '../game/game_session.dart';
import '../game/order/order_controller.dart';
import '../game/scramble/scramble_controller.dart';
import '../settings/settings_controller.dart';

/// Pick a game, then a topic. Tapping a topic starts a fresh level.
class CategoryScreen extends ConsumerWidget {
  const CategoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final mode = ref.watch(selectedModeProvider);
    final level = ref.watch(ageLevelProvider);
    final repo = ref.watch(wordRepositoryProvider);

    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.chooseCategory)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppConstants.pagePadding),
          children: [
            Text(AppStrings.chooseGame, style: theme.textTheme.titleMedium),
            const SizedBox(height: 10),
            Row(
              children: [
                for (final option in GameMode.values) ...[
                  Expanded(
                    child: _ModeCard(
                      mode: option,
                      selected: option == mode,
                      onTap: () => ref
                          .read(selectedModeProvider.notifier)
                          .select(option),
                    ),
                  ),
                  if (option != GameMode.values.last) const SizedBox(width: 12),
                ],
              ],
            ),
            const SizedBox(height: 24),
            Text(AppStrings.chooseCategory, style: theme.textTheme.titleMedium),
            const SizedBox(height: 10),
            for (final category in WordCategory.values) ...[
              _CategoryCard(
                category: category,
                wordCount: repo.pool(category, level).length,
                onTap: () => _start(context, ref, category, mode),
              ),
              const SizedBox(height: 12),
            ],
          ],
        ),
      ),
    );
  }

  void _start(
    BuildContext context,
    WidgetRef ref,
    WordCategory category,
    GameMode mode,
  ) {
    ref.read(selectedCategoryProvider.notifier).select(category);
    // Re-deal explicitly: picking the same topic twice would not change the
    // provider, so the controller would otherwise keep its finished state.
    switch (mode) {
      case GameMode.scramble:
        ref.read(scrambleControllerProvider.notifier).startRound();
      case GameMode.order:
        ref.read(orderControllerProvider.notifier).startRound();
    }
    context.pushNamed(AppRoutes.gameFor(mode));
  }
}

class _ModeCard extends StatelessWidget {
  const _ModeCard({
    required this.mode,
    required this.selected,
    required this.onTap,
  });

  final GameMode mode;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = scheme.primary;

    return Material(
      color: selected ? color.withValues(alpha: 0.16) : Colors.transparent,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          constraints: const BoxConstraints(minHeight: 120),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: selected ? color : scheme.outlineVariant,
              width: selected ? 3 : 1.5,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(ModeStyle.icon(mode), size: 34, color: color),
              const SizedBox(height: 8),
              Text(
                ModeStyle.label(mode),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                ModeStyle.blurb(mode),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CategoryCard extends StatelessWidget {
  const _CategoryCard({
    required this.category,
    required this.wordCount,
    required this.onTap,
  });

  final WordCategory category;
  final int wordCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = CategoryStyle.color(category);

    return Material(
      color: color.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(AppConstants.cardRadius),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppConstants.cardRadius),
        child: Container(
          constraints: const BoxConstraints(minHeight: 92),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppConstants.cardRadius),
            border: Border.all(color: color.withValues(alpha: 0.5), width: 2),
          ),
          child: Row(
            children: [
              Container(
                width: 58,
                height: 58,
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
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Icon(
                  CategoryStyle.icon(category),
                  color: Colors.white,
                  size: 30,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      CategoryStyle.label(category),
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '$wordCount words at this level',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.play_circle_fill_rounded, color: color, size: 34),
            ],
          ),
        ),
      ),
    );
  }
}
