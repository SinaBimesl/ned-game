package com.example.ned_word

import android.speech.tts.TextToSpeech
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.util.Locale

class MainActivity : FlutterActivity() {
    private var speech: TextToSpeech? = null
    private var speechReady = false
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        speech = TextToSpeech(applicationContext) { status ->
            if (status == TextToSpeech.SUCCESS) {
                val available = speech?.setLanguage(Locale.US)
                speechReady = available != null && available >= TextToSpeech.LANG_AVAILABLE
                // Prefer a voice that is usable without a network connection.
                speech?.voices?.firstOrNull {
                    it.locale == Locale.US && !it.isNetworkConnectionRequired
                }?.let { speech?.voice = it }
                speech?.setSpeechRate(0.8f)
            }
        }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "ned_word/speech")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "speak" -> {
                        val word = call.arguments as? String
                        result.success(if (speechReady && word != null) {
                            speech?.speak(word, TextToSpeech.QUEUE_FLUSH, null, "word") == TextToSpeech.SUCCESS
                        } else false)
                    }
                    "stop" -> { speech?.stop(); result.success(null) }
                    else -> result.notImplemented()
                }
            }
    }
    override fun onPause() { speech?.stop(); super.onPause() }
    override fun onDestroy() { speech?.stop(); speech?.shutdown(); speech = null; super.onDestroy() }
}
