import 'dart:js_interop';

@JS('window.speechSynthesis')
external _SpeechSynthesis? get _synthesis;

@JS()
extension type _SpeechSynthesis(JSObject _) implements JSObject {
  external void speak(_Utterance utterance);
  external JSArray<_Voice> getVoices();
  external void cancel();
}

@JS()
extension type _Voice(JSObject _) implements JSObject {
  external String get lang;
  external bool get localService;
}

@JS('SpeechSynthesisUtterance')
extension type _Utterance._(JSObject _) implements JSObject {
  external factory _Utterance(String text);
  external set lang(String value);
  external set rate(double value);
  external set voice(_Voice value);
}

Future<bool> speak(String word) async {
  try {
    final voice = _synthesis;
    if (voice == null) return false;
    var voices = voice.getVoices().toDart;
    if (voices.isEmpty) {
      await Future<void>.delayed(const Duration(milliseconds: 250));
      voices = voice.getVoices().toDart;
    }
    final english = voices
        .where((v) => v.lang.toLowerCase().startsWith('en'))
        .toList();
    if (english.isEmpty) return false;
    final selected =
        english.where((v) => v.localService).firstOrNull ?? english.first;
    voice.cancel();
    voice.speak(
      _Utterance(word)
        ..voice = selected
        ..lang = selected.lang
        ..rate = 0.8,
    );
    return true;
  } catch (_) {
    return false;
  }
}

Future<void> stopSpeech() async {
  _synthesis?.cancel();
}
