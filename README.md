# Ned Word

A Flutter word game: read the clue, tap letters from the tray to spell the answer.

## Structure

```
lib/
  main.dart                 app entry, loads SharedPreferences
  app.dart                  MaterialApp.router + GoRouter routes
  core/
    theme/                  color palette and ThemeData
    constants/              gameplay tuning, prefs keys, UI strings
    audio/                  just_audio wrapper for music and effects
  data/
    models/                 Word, GameState, GameSettings
    words/                  word bank + WordRepository
  features/
    home/                   home screen, persisted progress
    game/                   game screen, GameController, game widgets
    settings/               settings screen and controller
  shared/
    widgets/                buttons, stat chips, letter tiles
```

State management is Riverpod (`NotifierProvider`), routing is `go_router`,
persistence is `shared_preferences`, audio is `just_audio`.

## Getting started

Platform folders (`android/`, `ios/`, `web/`) are not in the repo yet. With the
Flutter SDK installed, generate them in place:

```bash
flutter create --platforms=android,ios,web --project-name ned_word .
flutter pub get
flutter run
```

`flutter create` will not touch existing files under `lib/`. It may rewrite
`pubspec.yaml`, so check `git diff pubspec.yaml` afterwards and restore the
dependency list if needed.

## Tests

```bash
flutter test
```
