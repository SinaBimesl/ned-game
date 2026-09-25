import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';

/// A single letter square, used both in the answer slots and the tray.
class LetterTile extends StatelessWidget {
  const LetterTile({
    super.key,
    required this.letter,
    this.onTap,
    this.used = false,
    this.highlight,
  });

  final String letter;
  final VoidCallback? onTap;

  /// Greys the tile out once its letter has been moved into the answer.
  final bool used;

  /// Overrides the background, e.g. green for a correct answer.
  final Color? highlight;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final background = highlight ??
        (used ? scheme.surfaceContainerHighest : scheme.primaryContainer);
    final foreground =
        highlight != null ? Colors.white : scheme.onPrimaryContainer;

    return Semantics(
      button: onTap != null,
      label: letter.isEmpty ? 'empty slot' : letter,
      child: GestureDetector(
        onTap: used ? null : onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          width: AppConstants.tileSize,
          height: AppConstants.tileSize,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: used ? background.withValues(alpha: 0.4) : background,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: scheme.outlineVariant),
          ),
          child: Text(
            letter,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w700,
              color: used ? foreground.withValues(alpha: 0.35) : foreground,
            ),
          ),
        ),
      ),
    );
  }
}
