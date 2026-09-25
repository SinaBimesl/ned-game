import 'package:flutter/material.dart';

import '../../../data/models/game_state.dart';
import '../../../shared/widgets/letter_tile.dart';

/// Tappable pool of letters below the answer slots.
class LetterTray extends StatelessWidget {
  const LetterTray({super.key, required this.state, required this.onTap});

  final GameState state;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 10,
      runSpacing: 10,
      children: List.generate(state.tray.length, (i) {
        return LetterTile(
          letter: state.tray[i],
          used: state.selected.contains(i),
          onTap: () => onTap(i),
        );
      }),
    );
  }
}
