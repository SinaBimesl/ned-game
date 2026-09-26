import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/router/app_routes.dart';
import '../../data/models/game_mode.dart';
import 'order/order_controller.dart';
import 'scramble/scramble_controller.dart';

/// Deals a fresh level for [mode] and returns the route that plays it.
///
/// Re-dealing explicitly matters because the controllers only rebuild when the
/// selected topic changes - replaying the same topic would otherwise resume a
/// finished game.
String restartGame(WidgetRef ref, GameMode mode) {
  switch (mode) {
    case GameMode.scramble:
      ref.read(scrambleControllerProvider.notifier).startRound();
    case GameMode.order:
      ref.read(orderControllerProvider.notifier).startRound();
  }
  return AppRoutes.gameFor(mode);
}
