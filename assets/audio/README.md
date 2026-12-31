# Game audio

`tap.wav`, `correct.wav` and `wrong.wav` are short non-musical interface effects created for this game at 22,050 Hz, mono PCM. `silence.wav` is retained as a fallback.

`theme.mp3` is an original 16-second instrumental loop made for this game with `tool/generate_soundtrack.py`. It combines synthesized pads and plucks and uses no third-party melody, recording or sample. The bundled mono MP3 is 128,774 bytes at 64 kbps. Music starts after a game-start gesture, loops at 10% volume, stops when backgrounded, and has an independent saved switch. Existing explicit music preferences are respected.

Pronunciation uses Android device TTS or browser speech synthesis. Install an English voice when the device reports that pronunciation is unavailable.
