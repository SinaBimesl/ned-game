# Ned Word

An English vocabulary game built with Flutter for children, teens and adults. Version 1.1 contains 162 words across animals, numbers, colors, everyday objects, actions, food and travel.

- **Word Scramble** practises spelling from a picture and letter tiles.
- **Word Order** practises alphabetical order. Each set stays within the selected age pool. Words can repeat between sets.
- **Challenge arcade** adds Picture quest, Sound detective and Meaning match. Every quest stays within the selected age and topic. Three difficulty tiers increase question counts and choices. Three consecutive correct answers earn a bonus.
- **Word studio** introduces picture cards, English pronunciation and Persian meanings. Reveal the answer, then mark the words you know. Learned words persist locally.
- Each game starts with 20 welcome points and three hearts. Spelling and ordering hints cost five points, so help is available from the first puzzle.
- Game levels, sound preferences and best scores stay on the device. Settings can reset progress and learned words.

The interface is English with Persian learning hints and meanings. Age groups choose vocabulary complexity and do not assess proficiency. No account or backend is required.

## Development

Use the existing checkout. Android and web platform folders are included. The verified Cloud toolchain is Flutter 3.50.4, Dart 3.14.4, JDK 21, Android SDK 36 and NDK 28.2.13676358. Material widgets use Flutter's official `material_ui` package. The application lockfile is retained for reproducible dependency resolution.

In this Cloud environment, activate the retained tools and writable caches first.

```bash
source tool/cloud-env.sh
python3 tool/configure_gradle_proxy.py
flutter pub get --enforce-lockfile
flutter analyze
flutter test
```

Run on an available supported Android device with `flutter run`. Build separate Release APKs to reduce the download needed by each architecture.

```bash
flutter build apk --release --split-per-abi --no-pub
```

The web build bundles its graphics renderer and Arabic font locally.

```bash
flutter build web --release --no-web-resources-cdn --no-wasm-dry-run
```

## Sound and offline learning

Three bundled WAV files provide short interface feedback. Android pronunciation uses the device's Text-to-speech engine with an English voice, preferring an offline voice. Install an English voice through Android Text-to-speech settings if needed. The Listen button explains unavailable speech and muted sound.

Web pronunciation uses browser speech synthesis and checks that an English voice is available. Voice availability and network needs depend on the browser and installed voices. Vocabulary, illustrations, learning hints and saved progress are local. A bundled original 16-second MP3 loop plays quietly at 10% volume after starting a game. Background music has a separate saved switch and stops when the app is backgrounded. Effects and speech have their own switch.

## Artwork and size

The fox logo and the animal, object, action, food and travel illustrations were generated for this project. Five four-column, six-row sheets share the pictures. Colors and numbers use lightweight Flutter rendering. Noto Sans Arabic is bundled under the SIL Open Font License in `assets/fonts/OFL.txt`. The license accompanies the font in the packaged assets.

Source images, fonts and effects occupy approximately 10.2 MiB. Final APK sizes and checksums are recorded in [the delivery report](docs/delivery.md). These are separate measurements.

## Validation and release status

Static analysis passes and all 63 Flutter tests pass. A real Chromium smoke test covers learning, the spelling board, a complete ordering level and persistence after reload. A second session plays a full meaning quest with a deliberate wrong answer and verifies real low-volume MP3 playback and the saved music switch. Android Release APKs build successfully.

Android runtime testing is blocked by this Cloud machine's unsupported software emulator setup. The emulator failed in Android system services before the game ran. Physical-device speech quality, startup, memory and low-end responsiveness remain unverified.

The APKs retain the existing example application ID and debug signing configuration. They are test builds compiled in Release mode. Store publication needs the owner's identity and signing configuration. No GitHub push or store publication has been performed.

See [the checklist](docs/PLAN.md), [validation details](docs/development-validation.md) and [the delivery report](docs/delivery.md).
