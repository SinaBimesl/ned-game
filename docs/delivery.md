# Delivery artifacts

Version 1.0.0. The APKs are optimized Release builds with the existing debug signing configuration and example application ID. They are intended for installation and testing. Store publication requires owner-controlled identity and signing.

| File | Architecture | Bytes | MiB |
| --- | --- | --- | --- |
| `ned-word-1.0.0-armeabi-v7a.apk` | armeabi-v7a | 23,828,078 | 22.72 |
| `ned-word-1.0.0-arm64-v8a.apk` | arm64-v8a | 26,126,130 | 24.92 |
| `ned-word-1.0.0-x86_64.apk` | x86_64 | 27,427,414 | 26.16 |

Artifacts are saved in `/workspace/deliverables`. ARM64 suits most modern Android phones. ARMv7 is provided for compatible older 32-bit phones. x86_64 is provided for supported emulators and devices.

Each APK passed signature verification, ZIP CRC validation, 16 KiB native-library page alignment checks, required-asset checks, and package metadata checks. Minimum Android API is 24 and target API is 36. Each package includes only its intended native architecture.

The Arabic font license is included in every APK. The application is compiled in Release mode and is not marked debuggable. Its signing key remains the existing test/debug key.

Android runtime tests were blocked by an unstable software emulator without KVM. No successful Android app startup, audible Android speech test or physical-device performance result is claimed.

Exact delivery checksums follow. The same values are recorded in `SHA256SUMS.txt` and `apk-verification.json` beside the files.

- `ned-word-1.0.0-armeabi-v7a.apk`
  `16017f6f3634678486da09f77f522851beff39c6b129ce041b96103df80edb3a`
- `ned-word-1.0.0-arm64-v8a.apk`
  `3d740e20eb4412ed8113567c478fcb7e16fb528ef36b2cd01af6f5c1f378fa89`
- `ned-word-1.0.0-x86_64.apk`
  `481df39841fbe6f25cee2e9f1fd0a14aa08c98525d6ca760412bb4520cd64bc7`
