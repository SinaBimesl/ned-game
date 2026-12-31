# Move Ned Word to your local computer

The transfer ZIP contains the ARM64 Android APK and a self-contained Git bundle with the complete `work` branch history. It includes the game changes committed in `e060673`, `cde4cfb` and `7a2ff95`, plus this handoff guide. No push has been performed.

Use the chat attachment's **Save as...** action to download the ZIP onto your own computer, then extract it. Cloud filesystem paths belong to the remote workspace. They do not indicate that a file has already been saved on your computer.

## Restore into a new local folder

Open a local terminal in the extracted transfer folder and run:

```sh
git clone --branch work ./ned-word-1.1.0.bundle ned-game
cd ned-game
git remote set-url origin https://github.com/SinaBimesl/ned-game.git
git status
git log -4 --oneline
```

This restores the source files and their commits. The APK is beside the bundle in the extracted transfer folder. The `work` branch is ready for you to push when you choose:

```sh
git push -u origin work
```

## Import into an existing local clone

From your existing `ned-game` checkout, replace the bundle path below with its local path. Choose an unused import branch name if `ned-cloud-work` already exists. Save your existing local edits before switching branches.

```sh
git fetch /path/to/ned-word-1.1.0.bundle work:ned-cloud-work
git switch ned-cloud-work
git log -4 --oneline
```

You can then review, merge or push that branch through your normal workflow. No force push or history rewrite is needed.

## APK and validation

The APK is a Release-mode test build for Android 7.0 or later on ARM64 devices. It retains the existing test signing key and example application ID. The game source passed 63 Flutter tests, static analysis and Chromium gameplay checks. Native Android runtime and physical-device speech quality remain unverified because the Cloud software emulator was unstable.

`SHA256SUMS.txt` in the transfer ZIP records the APK and bundle checksums. The ZIP also includes the validation report. Build caches, SDK installations, local Git configuration and credentials are excluded from the transfer.
