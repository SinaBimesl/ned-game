"""Verify release packages, record exact sizes, and copy local delivery artifacts."""
import hashlib
import json
import os
import shutil
import subprocess
import zipfile
from pathlib import Path

root = Path(__file__).resolve().parents[1]
sdk = Path(os.environ.get('ANDROID_HOME', '/workspace/android-sdk'))
tools = sdk / 'build-tools' / '36.0.0'
output = Path(os.environ.get('NED_VALIDATION_OUTPUT', '/workspace/deliverables'))
output.mkdir(parents=True, exist_ok=True)
required = [
    'assets/flutter_assets/assets/images/brand/logo.png',
    'assets/flutter_assets/assets/images/atlases/animals.png',
    'assets/flutter_assets/assets/images/atlases/objects.png',
    'assets/flutter_assets/assets/images/atlases/verbs.png',
    'assets/flutter_assets/assets/images/atlases/food.png',
    'assets/flutter_assets/assets/images/atlases/travel.png',
    'assets/flutter_assets/assets/audio/theme.mp3',
    'assets/flutter_assets/assets/audio/tap.wav',
    'assets/flutter_assets/assets/audio/correct.wav',
    'assets/flutter_assets/assets/audio/wrong.wav',
    'assets/flutter_assets/assets/fonts/NotoSansArabic.ttf',
    'assets/flutter_assets/assets/fonts/OFL.txt',
]
report = []
for abi in ['armeabi-v7a', 'arm64-v8a', 'x86_64']:
    apk = root / 'build/app/outputs/flutter-apk' / f'app-{abi}-release.apk'
    subprocess.run([str(tools / 'apksigner'), 'verify', str(apk)], check=True)
    subprocess.run([str(tools / 'zipalign'), '-c', '-P', '16', '4', str(apk)], check=True)
    metadata = subprocess.check_output([str(tools / 'aapt2'), 'dump', 'badging', str(apk)], text=True)
    assert "name='com.example.ned_word'" in metadata
    assert "versionName='1.1.0'" in metadata
    # Flutter adds an ABI offset to the pubspec build number for split APKs.
    version_code = {'armeabi-v7a': 1002, 'arm64-v8a': 2002, 'x86_64': 4002}[abi]
    assert f"versionCode='{version_code}'" in metadata
    assert "minSdkVersion:'24'" in metadata
    assert "targetSdkVersion:'36'" in metadata
    assert "application-label:'Ned Word'" in metadata
    assert 'application-debuggable' not in metadata
    with zipfile.ZipFile(apk) as archive:
        assert archive.testzip() is None
        names = archive.namelist()
        assert set(required).issubset(names)
        for name in required:
            source = root / name.removeprefix('assets/flutter_assets/')
            assert archive.read(name) == source.read_bytes(), name
        assert archive.read('assets/flutter_assets/assets/fonts/OFL.txt') == (root / 'assets/fonts/OFL.txt').read_bytes()
        abis = {name.split('/')[1] for name in names if name.startswith('lib/') and name.endswith('.so')}
        assert abis == {abi}, abis
        assert f'lib/{abi}/libapp.so' in names
        assert f'lib/{abi}/libflutter.so' in names
    target = output / f'ned-word-1.1.0-{abi}.apk'
    shutil.copyfile(apk, target)
    target.chmod(0o644)
    digest = hashlib.sha256(target.read_bytes()).hexdigest()
    report.append({'file': target.name, 'architecture': abi, 'versionCode': version_code, 'bytes': target.stat().st_size,
                   'MiB': round(target.stat().st_size / 1048576, 2), 'sha256': digest})
(output / 'apk-verification.json').write_text(json.dumps(report, indent=2) + '\n')
(output / 'SHA256SUMS.txt').write_text(''.join(f"{row['sha256']}  {row['file']}\n" for row in report))
lines = [
    '# Delivery artifacts', '',
    'Version 1.1.0. The APKs are optimized Release builds with the existing debug signing configuration and example application ID. They are intended for installation and testing. Store publication requires owner-controlled identity and signing.', '',
    '| File | Architecture | Bytes | MiB |', '| --- | --- | --- | --- |',
]
for row in report:
    lines.append(f"| `{row['file']}` | {row['architecture']} | {row['bytes']:,} | {row['MiB']} |")
lines.extend(['', 'Artifacts are saved in `/workspace/deliverables`. ARM64 suits most modern Android phones. ARMv7 is provided for compatible older 32-bit phones. x86_64 is provided for supported emulators and devices.', '',
              'Each APK passed signature verification, ZIP CRC validation, 16 KiB native-library page alignment checks, required-asset checks, and package metadata checks. Minimum Android API is 24 and target API is 36. Each package includes only its intended native architecture.', '',
              'The Arabic font license is included in every APK. The application is compiled in Release mode and is not marked debuggable. Its signing key remains the existing test/debug key.', '',
              'Android runtime tests were blocked by an unstable software emulator without KVM. No successful Android app startup, audible Android speech test or physical-device performance result is claimed.', '',
              'Exact delivery checksums follow. The same values are recorded in `SHA256SUMS.txt` and `apk-verification.json` beside the files.', ''])
for row in report:
    lines.extend([f"- `{row['file']}`", f"  `{row['sha256']}`"])
(root / 'docs/delivery.md').write_text('\n'.join(lines) + '\n')
print(json.dumps(report, indent=2))
