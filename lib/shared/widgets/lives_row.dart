import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';

/// Row of hearts showing how many lives are left.
class LivesRow extends StatelessWidget {
  const LivesRow({
    super.key,
    required this.lives,
    this.total = AppConstants.livesPerRound,
    this.size = 26,
  });

  final int lives;
  final int total;
  final double size;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Semantics(
      label: '$lives of $total lives left',
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: List<Widget>.generate(total, (i) {
          final filled = i < lives;
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            child: Icon(
              filled ? Icons.favorite_rounded : Icons.favorite_border_rounded,
              size: size,
              color: filled
                  ? AppColors.wrong
                  : scheme.outlineVariant,
            ),
          );
        }),
      ),
    );
  }
}
