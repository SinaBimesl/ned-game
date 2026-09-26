import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_constants.dart';
import '../settings/settings_controller.dart';

/// Player progress that survives restarts.
class Progress {
  const Progress({this.level = 1, this.highScore = 0});

  final int level;
  final int highScore;

  Progress copyWith({int? level, int? highScore}) => Progress(
        level: level ?? this.level,
        highScore: highScore ?? this.highScore,
      );
}

class ProgressController extends Notifier<Progress> {
  @override
  Progress build() {
    final prefs = ref.read(sharedPreferencesProvider);
    return Progress(
      level: prefs.getInt(AppConstants.keyLevel) ?? 1,
      highScore: prefs.getInt(AppConstants.keyHighScore) ?? 0,
    );
  }

  /// Records the result of a finished game, returning whether [score] beat the
  /// stored best. Only advances the level when the player actually finished it.
  Future<bool> recordRound({
    required int score,
    required bool levelCompleted,
  }) async {
    final prefs = ref.read(sharedPreferencesProvider);
    final isNewBest = score > state.highScore;
    var next = state;

    if (isNewBest) {
      next = next.copyWith(highScore: score);
      await prefs.setInt(AppConstants.keyHighScore, score);
    }
    if (levelCompleted) {
      next = next.copyWith(level: state.level + 1);
      await prefs.setInt(AppConstants.keyLevel, next.level);
    }

    state = next;
    return isNewBest;
  }

  Future<void> reset() async {
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.remove(AppConstants.keyLevel);
    await prefs.remove(AppConstants.keyHighScore);
    state = const Progress();
  }
}

final progressControllerProvider =
    NotifierProvider<ProgressController, Progress>(ProgressController.new);
