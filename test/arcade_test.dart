import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ned_word/core/audio/audio_service.dart';
import 'package:ned_word/core/constants/app_constants.dart';
import 'package:ned_word/data/models/vocabulary_word.dart';
import 'package:ned_word/features/arcade/arcade_controller.dart';
import 'package:ned_word/features/settings/settings_controller.dart';
import 'package:ned_word/features/home/progress_controller.dart';

void main() {
  Future<ProviderContainer> setup(DifficultyLevel age, int level) async {
    SharedPreferences.setMockInitialValues({
      AppConstants.keyAgeLevel: age.name,
      AppConstants.keyLevel: level,
    });
    final prefs = await SharedPreferences.getInstance();
    final c = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        audioServiceProvider.overrideWithValue(SilentAudioService()),
      ],
    );
    addTearDown(c.dispose);
    return c;
  }

  test('every new challenge keeps questions and distractors in the selected age pool', () async {
    for (final age in DifficultyLevel.values) {
      final c = await setup(age, 1);
      for (final mode in Challenge.values) {
        for (final topic in WordCategory.values) {
          final ctrl = c.read(arcadeProvider.notifier);
          ctrl.start(mode, topic);
          var s = c.read(arcadeProvider);
          expect(s.score, 20);
          while (!s.finished) {
            expect(s.current.level, age);
            expect(
              s.options.every((w) => w.level == age && w.category == topic),
              isTrue,
            );
            expect(
              s.options.map((w) => w.word).toSet().length,
              s.options.length,
            );
            ctrl.answer(s.current.word);
            ctrl.next();
            s = c.read(arcadeProvider);
          }
        }
      }
    }
  });
  test(
    'wrong choices cost one heart and cannot be spammed for extra penalties',
    () async {
      final c = await setup(DifficultyLevel.kids, 1);
      final ctrl = c.read(arcadeProvider.notifier);
      ctrl.start(Challenge.picture, WordCategory.animals);
      final s = c.read(arcadeProvider);
      final wrong = s.options.firstWhere((w) => w.word != s.current.word).word;
      ctrl.answer(wrong);
      ctrl.answer(wrong);
      expect(c.read(arcadeProvider).lives, 2);
      expect(c.read(arcadeProvider).score, 20);
    },
  );
  test(
    'tier boundaries increase choices and cap unique questions at the age pool',
    () async {
      for (final level in [1, 3, 4, 7, 8, 20]) {
        final c = await setup(DifficultyLevel.kids, level);
        c
            .read(arcadeProvider.notifier)
            .start(Challenge.picture, WordCategory.food);
        final s = c.read(arcadeProvider);
        expect(
          s.words.length,
          level < 4
              ? 5
              : level < 8
              ? 7
              : 8,
        );
        expect(s.options.length, level < 4 ? 3 : 4);
        expect(s.words.map((w) => w.word).toSet().length, s.words.length);
        expect(s.words.every((w) => w.level == DifficultyLevel.kids), isTrue);
      }
    },
  );
  test('three consecutive answers earn a streak bonus and a completed quest advances progress', () async {
    final c = await setup(DifficultyLevel.teens, 4);
    final ctrl = c.read(arcadeProvider.notifier);
    ctrl.start(Challenge.meaning, WordCategory.animals);
    expect(c.read(arcadeProvider).options.length, 4);
    expect(c.read(arcadeProvider).words.length, 7);
    for (var i = 0; i < 3; i++) {
      ctrl.answer(c.read(arcadeProvider).current.word);
      if (i < 2) ctrl.next();
    }
    expect(c.read(arcadeProvider).score, 55);
    ctrl.next();
    while (!c.read(arcadeProvider).finished) {
      ctrl.answer(c.read(arcadeProvider).current.word);
      ctrl.next();
    }
    await Future<void>.delayed(Duration.zero);
    expect(c.read(progressControllerProvider).level, 5);
  });
}
