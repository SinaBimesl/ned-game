import 'package:material_ui/material_ui.dart';

import '../../../shared/widgets/lives_row.dart';

/// Lives, step counter and progress bar shared by both game screens.
class GameHeader extends StatelessWidget {
  const GameHeader({
    super.key,
    required this.lives,
    required this.stepLabel,
    required this.progress,
    required this.color,
  });

  final int lives;
  final String stepLabel;
  final double progress;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            LivesRow(lives: lives),
            Text(
              stepLabel,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 10,
            color: color,
            backgroundColor: color.withValues(alpha: 0.18),
          ),
        ),
      ],
    );
  }
}
