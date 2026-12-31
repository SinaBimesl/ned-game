# Ned Word delivery checklist

Documentation and code comments must remain English. Persian vocabulary meanings and interface learning hints are educational app content.

## Completed implementation

- [x] Child, teen and adult vocabulary pools across five topics, with 114 words.
- [x] Spelling and alphabetical ordering games, levels, hints and local best scores.
- [x] Fix ordering rounds that previously leaked advanced vocabulary into child puzzles.
- [x] Word studio with illustrations, pronunciation, Persian meanings and saved learned words.
- [x] Generated fox logo, launcher icon, web branding and shared illustration sheets.
- [x] Bundled color and number clues, an Arabic font and its license.
- [x] Three short interface effects and English speech integration with availability feedback.
- [x] Home redesign with local learning progress.
- [x] English documentation audit and reusable Cloud activation helpers.

## Completed engineering checks

- [x] Toolchain installation and frozen dependency resolution.
- [x] Dart formatting and static analysis.
- [x] All 59 Flutter tests.
- [x] Small-screen learning flow at large text size.
- [x] Release web build and Chromium functional smoke test with persisted progress.
- [x] Release APK builds for ARMv7, ARM64 and x86_64.
- [x] Signature, package metadata and archive verification of delivery APKs.
- [x] Measured APK download sizes and recorded delivery checksums.
- [x] Saved reusable Install script and Start skill for environment review.

## Outside the completed Cloud validation

- [ ] Android app startup and audible speech on a supported emulator or a real device.
- [ ] Memory, startup and responsiveness measurements on a real low-end Android phone.
- [ ] Owner-controlled store publication with a final application ID and release signing.

The Cloud emulator attempts failed in Android system services before the game ran. This environment has no KVM. Those attempts do not establish an application defect or a passing Android runtime test. A supported device is needed for the remaining runtime checks. Store publication is a separate owner-controlled step and does not block delivery of installable test APKs.

See `development-validation.md` for evidence, reproduction steps and limitations. See `delivery.md` for artifact sizes, checksums and signing status.
