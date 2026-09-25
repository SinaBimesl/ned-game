import 'package:flutter/material.dart';

import '../../../core/constants/app_strings.dart';
import '../../../shared/widgets/app_button.dart';

/// Shown when a level is finished or the player runs out of lives.
class RoundOverPanel extends StatelessWidget {
  const RoundOverPanel({
    super.key,
    required this.won,
    required this.score,
    required this.onPlayAgain,
    required this.onHome,
  });

  final bool won;
  final int score;
  final VoidCallback onPlayAgain;
  final VoidCallback onHome;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              won ? Icons.celebration_rounded : Icons.sentiment_dissatisfied,
              size: 48,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(height: 12),
            Text(
              won ? AppStrings.levelComplete : AppStrings.gameOver,
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: 4),
            Text('${AppStrings.score}: $score',
                style: theme.textTheme.bodyMedium),
            const SizedBox(height: 20),
            AppButton(
              label: AppStrings.playAgain,
              icon: Icons.refresh,
              onPressed: onPlayAgain,
            ),
            const SizedBox(height: 10),
            AppButton(
              label: AppStrings.backToHome,
              outlined: true,
              onPressed: onHome,
            ),
          ],
        ),
      ),
    );
  }
}
