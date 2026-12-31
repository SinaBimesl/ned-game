import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ned_word/core/audio/audio_service.dart';
import 'package:ned_word/core/speech/speech_native.dart' as speech;
import 'package:ned_word/data/words/animal_words.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('ned_word/speech');
  final calls = <MethodCall>[];

  setUp(() {
    calls.clear();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          calls.add(call);
          return call.method == 'speak' ? true : null;
        });
  });
  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  test(
    'pronunciation forwards the English answer to the native engine',
    () async {
      final audio = AudioService();
      await audio.playWord(kAnimalWords.first);
      expect(audio.lastSpeechWorked, isTrue);
      expect(calls.single.method, 'speak');
      expect(calls.single.arguments, 'cat');
      await audio.dispose();
      expect(calls.last.method, 'stop');
    },
  );
  test('muting sound prevents pronunciation calls', () async {
    final audio = AudioService()..soundEnabled = false;
    await audio.playWord(kAnimalWords.first);
    expect(calls, isEmpty);
    await audio.dispose();
  });
  test('a missing engine produces an explicit unavailable result', () async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async => false);
    expect(await speech.speak('cat'), isFalse);
  });
  test('an unavailable platform completes without an uncaught error', () async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
    expect(await speech.speak('cat'), isFalse);
    await speech.stopSpeech();
  });
}
