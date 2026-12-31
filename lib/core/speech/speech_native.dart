import 'package:flutter/services.dart';

const _channel = MethodChannel('ned_word/speech');
Future<bool> speak(String word) async {
  try {
    return await _channel.invokeMethod<bool>('speak', word) ?? false;
  } catch (_) {
    return false;
  }
}

Future<void> stopSpeech() async {
  try {
    await _channel.invokeMethod<void>('stop');
  } catch (_) {}
}
