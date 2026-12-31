# Delivery artifacts

Version 1.1.0. The APKs are optimized Release builds with the existing debug signing configuration and example application ID. They are intended for installation and testing. Store publication requires owner-controlled identity and signing.

| File | Architecture | Bytes | MiB |
| --- | --- | --- | --- |
| `ned-word-1.1.0-armeabi-v7a.apk` | armeabi-v7a | 28,531,566 | 27.21 |
| `ned-word-1.1.0-arm64-v8a.apk` | arm64-v8a | 30,846,002 | 29.42 |
| `ned-word-1.1.0-x86_64.apk` | x86_64 | 32,147,286 | 30.66 |

Artifacts are saved in `/workspace/deliverables`. ARM64 suits most modern Android phones. ARMv7 is provided for compatible older 32-bit phones. x86_64 is provided for supported emulators and devices.

Each APK passed signature verification, ZIP CRC validation, 16 KiB native-library page alignment checks, required-asset checks, and package metadata checks. Minimum Android API is 24 and target API is 36. Each package includes only its intended native architecture.

The Arabic font license is included in every APK. The application is compiled in Release mode and is not marked debuggable. Its signing key remains the existing test/debug key.

Android runtime tests were blocked by an unstable software emulator without KVM. No successful Android app startup, audible Android speech test or physical-device performance result is claimed.

Exact delivery checksums follow. The same values are recorded in `SHA256SUMS.txt` and `apk-verification.json` beside the files.

- `ned-word-1.1.0-armeabi-v7a.apk`
  `e3e6da6e7e8744db2ddd8e4a49143c663acbe764968c9c68b6f09c1515859f59`
- `ned-word-1.1.0-arm64-v8a.apk`
  `0b5a74bb103381a6ad7bc1cf822ea1408f6ae265c338a22da8062a73e66c536a`
- `ned-word-1.1.0-x86_64.apk`
  `172a054a7e36964f1d64f4c410504d59ae426991ba9eb66a2c94a1e8fcc6a301`
