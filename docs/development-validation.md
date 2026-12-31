# Development validation

## Passed

- Flutter 3.50.4 with Dart 3.14.4, Eclipse Temurin JDK 21, Android SDK 36 and NDK 28.2.13676358 are installed in the Cloud workspace.
- Frozen dependency resolution succeeds with the retained application lockfile.
- All 66 Dart files pass formatting checks.
- `flutter analyze` reports no issues.
- All 59 Flutter tests pass. Coverage includes controllers, persistence, the native speech channel, missing speech support, all 114 vocabulary clues and meanings, a complete learning-card flow, and a 320 by 640 viewport at 1.6 times text size.
- Ordering sets stay within the selected age pool. A regression check covers all categories and ages. Words may repeat between sets, while each set contains distinct words.
- The release web build succeeds. The WebAssembly compatibility dry run also succeeded before the final web speech availability improvement. The final delivered web build uses JavaScript.
- A real headless Chromium session at 390 by 844 exercises first launch, age selection, Persian answer reveal, learned-word persistence, the spelling board, four complete ordering rounds, result navigation and saved level after reload. The run has no uncaught page errors or external renderer/font requests.
- Generated artwork and the revealed Persian meaning were visually inspected in browser captures.
- Android Release APKs build for ARMv7, ARM64 and x86_64. The APKs use code shrinking, resource shrinking and icon font tree shaking.
- APK signature and archive checks are recorded alongside the delivery files. The generated APK metadata reports minimum Android API 24 and target API 36.
- All Markdown and text documentation is English. Persian learning meanings and interface hints remain app content. The bundled Arabic font includes its SIL Open Font License.

## Android runtime limitation

This Cloud machine has no KVM hardware acceleration. Forced TCG software emulator attempts on Android API 36 and API 29 did not reach stable readiness for app testing. API 29 exposed an ADB connection, but installation first failed inside the Android PackageManager with a null PackageManagerInternal reference. The emulator later logged DeadSystemException in the system permission controller before the game had run.

These are environment failures. App startup, audible Android pronunciation, actual device memory use and low-end device responsiveness have not been verified. A connected ADB endpoint was not counted as a passing app test. The unstable emulators were stopped.

## Release boundary

The artifacts are installable test builds compiled in Release mode. They retain the repository's existing debug signing configuration and `com.example.ned_word` application ID. Store publication needs the owner's final identity and signing configuration. No store publication or GitHub push has been performed.

The current Gradle and Kotlin versions are supported by the pinned Flutter SDK but emit future-support deprecation warnings. Some dependencies emit Java 8 source-target and legacy Android DSL warnings. No build validation, TLS verification, checksum check or test assertion was disabled to complete the builds.

Speech depends on an installed English voice. Android prefers an offline voice. Browser speech prefers an available local English voice and reports missing speech support. Physical-device voice quality is unverified.

## Reproduction

Run from the existing checkout at `/workspace/ned-game`.

```bash
source tool/cloud-env.sh
python3 tool/configure_gradle_proxy.py
flutter pub get --enforce-lockfile
flutter analyze
flutter test
flutter build apk --release --split-per-abi --no-pub
flutter build web --release --no-web-resources-cdn --no-wasm-dry-run
```

For the browser smoke test, serve `build/web` internally on loopback port 4173, then run `node tool/web_smoke.cjs`. The script uses the installed Playwright module at `/workspace/web-tests/node_modules/playwright`, with an optional `NED_PLAYWRIGHT_MODULE` override. It saves captures under `/workspace/deliverables` by default. This internal test server is separate from a user-facing Cloud preview.
