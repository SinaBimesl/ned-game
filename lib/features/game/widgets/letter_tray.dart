import 'package:material_ui/material_ui.dart';

import '../../../data/models/game_status.dart';
import '../../../data/models/scramble_state.dart';
import '../../../shared/widgets/letter_tile.dart';

/// Tappable pool of letters below the answer slots.
class LetterTray extends StatelessWidget {
  const LetterTray({super.key, required this.state, required this.onTap});

  final ScrambleState state;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    if (state.isEmpty) return const SizedBox.shrink();

    final playable = state.status == GameStatus.playing;
    final size = state.tray.length > 10 ? 54.0 : 62.0;

    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 10,
      runSpacing: 10,
      children: List<Widget>.generate(state.tray.length, (i) {
        return LetterTile(
          letter: state.tray[i],
          size: size,
          used: state.selected.contains(i),
          onTap: playable ? () => onTap(i) : null,
        );
      }),
    );
  }
}
