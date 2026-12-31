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
  `db2ff3076f8088ba28041fd6c0faaaf13e8baa7ac984165421317911d3351b0e`
- `ned-word-1.0.0-arm64-v8a.apk`
  `ab7998b010c248d3bbb865120b6762d647c3c9d45ec5d623d78f4e9f78fc9cff`
- `ned-word-1.0.0-x86_64.apk`
  `90c93d7f1f03879d34c31aa4026add42bcb9aea1ae710ff9b264420980bb4f34`
