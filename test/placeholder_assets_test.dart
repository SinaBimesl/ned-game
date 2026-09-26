import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ned_word/core/audio/audio_service.dart';
import 'package:ned_word/data/models/vocabulary_word.dart';
import 'package:ned_word/data/words/vocabulary_bank.dart';
import 'package:ned_word/shared/widgets/word_image.dart';

const VocabularyWord _cat = VocabularyWord(
  word: 'cat',
  image: 'cat.png',
  audio: 'cat.mp3',
  level: DifficultyLevel.kids,
  category: WordCategory.animals,
);

Future<void> pumpWordImage(
  WidgetTester tester, {
  required bool showWord,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: Center(child: WordImage(word: _cat, showWord: showWord)),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  group('WordImage placeholder', () {
    testWidgets('renders the word on a coloured tile when art is missing',
        (tester) async {
      await pumpWordImage(tester, showWord: true);

      // No artwork is bundled, so the fallback must be what renders - and it
      // must not throw while doing it.
      expect(tester.takeException(), isNull);
      expect(find.text('CAT'), findsOneWidget);
      expect(find.byIcon(Icons.pets_rounded), findsOneWidget);
    });

    testWidgets('hides the word when it is the answer', (tester) async {
      await pumpWordImage(tester, showWord: false);

      expect(tester.takeException(), isNull);
      expect(find.text('CAT'), findsNothing);
      expect(find.text('?'), findsOneWidget);
    });

    testWidgets('survives every word in the database', (tester) async {
      for (final word in kAllWords) {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(body: Center(child: WordImage(word: word))),
          ),
        );
        await tester.pump();
        expect(tester.takeException(), isNull, reason: 'threw on ${word.word}');
      }
    });
  });

  group('AudioService', () {
    test('completes and latches off when the plugin is missing', () async {
      final audio = AudioService();
      expect(audio.isUnavailable, isFalse);

      // No just_audio plugin is registered in a unit test, which is the same
      // situation as running on a platform it does not implement. Every call
      // must still complete rather than hang or escape an exception.
      await audio.playTap();
      expect(audio.isUnavailable, isTrue,
          reason: 'the first failure should write audio off');

      // Once latched, later calls return immediately instead of stalling again.
      final watch = Stopwatch()..start();
      await audio.playCorrect();
      await audio.playWrong();
      await audio.playWord(_cat);
      await audio.startMusic();
      await audio.stopMusic();
      watch.stop();
      expect(watch.elapsed, lessThan(AudioService.callTimeout));

      await audio.dispose();
    }, timeout: const Timeout(Duration(seconds: 60)));

    test('respects the sound and music toggles', () async {
      final audio = AudioService()
        ..soundEnabled = false
        ..musicEnabled = false;
      await audio.playTap();
      await audio.playWord(_cat);
      await audio.startMusic();
      await audio.dispose();
    });

    test('the silent fallback asset is declared', () {
      expect(AudioService.silenceAsset, 'assets/audio/silence.wav');
    });
  });
}
