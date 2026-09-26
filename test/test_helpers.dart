import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ned_word/core/audio/audio_service.dart';
import 'package:ned_word/data/models/scramble_state.dart';
import 'package:ned_word/features/settings/settings_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// A container wired with in-memory preferences and a silent audio service, so
/// controller tests never touch a platform plugin.
Future<ProviderContainer> makeContainer({
  Map<String, Object> prefs = const <String, Object>{},
  List<Override> overrides = const <Override>[],
}) async {
  SharedPreferences.setMockInitialValues(prefs);
  final store = await SharedPreferences.getInstance();
  final container = ProviderContainer(
    overrides: <Override>[
      sharedPreferencesProvider.overrideWithValue(store),
      audioServiceProvider.overrideWithValue(SilentAudioService()),
      ...overrides,
    ],
  );
  addTearDown(container.dispose);
  return container;
}

/// Tray indices that spell the current answer, in order.
List<int> correctPicks(ScrambleState state) {
  final answer = state.currentWord.letters;
  final used = <int>{};
  final picks = <int>[];
  for (final letter in answer) {
    for (var i = 0; i < state.tray.length; i++) {
      if (!used.contains(i) && state.tray[i] == letter) {
        used.add(i);
        picks.add(i);
        break;
      }
    }
  }
  return picks;
}

/// A full-length guess that is definitely wrong, built by swapping two letters
/// of the correct answer that differ.
List<int> wrongPicks(ScrambleState state) {
  final picks = correctPicks(state);
  final letters = picks.map((i) => state.tray[i]).toList();
  for (var i = 1; i < letters.length; i++) {
    if (letters[i] != letters[0]) {
      final swapped = List<int>.from(picks);
      swapped[0] = picks[i];
      swapped[i] = picks[0];
      return swapped;
    }
  }
  throw StateError('every letter of ${state.currentWord.word} is identical');
}
