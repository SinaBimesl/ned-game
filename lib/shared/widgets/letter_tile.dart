import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_constants.dart';

/// A single letter square, used both in the answer slots and the tray.
class LetterTile extends StatelessWidget {
  const LetterTile({
    super.key,
    required this.letter,
    this.onTap,
    this.used = false,
    this.highlight,
    this.size = AppConstants.tileSize,
  });

  final String letter;
  final VoidCallback? onTap;

  /// Greys the tile out once its letter has been moved into the answer.
  final bool used;

  /// Overrides the background, e.g. green for a correct answer.
  final Color? highlight;

  final double size;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final background =
        highlight ??
        (used ? scheme.surfaceContainerHighest : scheme.primaryContainer);
    final foreground = highlight != null
        ? Colors.white
        : scheme.onPrimaryContainer;
    final enabled = onTap != null && !used;

    return Semantics(
      button: enabled,
      label: letter.isEmpty ? 'empty slot' : letter,
      child: GestureDetector(
        onTap: enabled ? onTap : null,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          curve: Curves.easeOut,
          width: size,
          height: size,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: used ? background.withValues(alpha: 0.35) : background,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: highlight ?? scheme.outlineVariant,
              width: highlight != null ? 2.5 : 1.5,
            ),
            boxShadow: used || highlight != null
                ? null
                : <BoxShadow>[
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.08),
                      blurRadius: 6,
                      offset: const Offset(0, 3),
                    ),
                  ],
          ),
          child: Text(
            letter,
            style: TextStyle(
              fontSize: size * 0.44,
              fontWeight: FontWeight.w900,
              color: used ? foreground.withValues(alpha: 0.35) : foreground,
            ),
          ),
        ),
      ),
    );
  }
}
