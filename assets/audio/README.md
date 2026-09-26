# Game audio

`AudioService` looks for:

- `correct.mp3`
- `wrong.mp3`
- `tap.mp3`
- `theme.mp3` (looping music)
- `silence.wav` — the silent placeholder played when a word recording is
  missing. This one **is** committed; do not delete it.

Per-word pronunciations live in `words/`. Missing files are ignored at runtime,
so the app runs fine before they exist.
