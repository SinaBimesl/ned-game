import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ned_word/core/audio/audio_service.dart';
import 'package:ned_word/data/words/vocabulary_bank.dart';
import 'package:ned_word/data/words/word_meanings.dart';
import 'package:ned_word/features/learn/learning_controller.dart';
import 'package:ned_word/features/settings/settings_controller.dart';
import 'package:ned_word/shared/widgets/word_art.dart';

void main() {
  test('every learning word has a translation and a visual clue', () {
    for (final word in kAllWords) {
      expect(wordMeanings[word.word], isNotEmpty, reason: word.word);
      final covered =
          WordArt.sheets[word.category]?.contains(word.word) == true ||
          WordArt.colors.containsKey(word.word) ||
          WordArt.numbers.containsKey(word.word);
      expect(covered, isTrue, reason: word.word);
    }
  });
  test('learned words survive a new session and can be reset', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    ProviderContainer createContainer() => ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        audioServiceProvider.overrideWithValue(SilentAudioService()),
      ],
    );
    final first = createContainer();
    await first.read(learningControllerProvider.notifier).toggle('cat');
    expect(first.read(learningControllerProvider), contains('cat'));
    first.dispose();
    final second = createContainer();
    expect(second.read(learningControllerProvider), contains('cat'));
    await second.read(learningControllerProvider.notifier).toggle('cat');
    expect(second.read(learningControllerProvider), isEmpty);
    await second.read(learningControllerProvider.notifier).toggle('dog');
    await second.read(learningControllerProvider.notifier).reset();
    second.dispose();
    final third = createContainer();
    expect(third.read(learningControllerProvider), isEmpty);
    third.dispose();
  });
}
