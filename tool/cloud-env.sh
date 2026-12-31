#!/usr/bin/env bash
# Source this file in the Cloud checkout before running Flutter or Gradle.
# Retained tools live beside the checkout. The user's HOME is left intact.
NED_WORKSPACE="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." && pwd)"
export PUB_CACHE="${PUB_CACHE:-$NED_WORKSPACE/.pub-cache}"
export XDG_CONFIG_HOME="${XDG_CONFIG_HOME:-$NED_WORKSPACE/.config}"
export ANALYZER_STATE_LOCATION_OVERRIDE="${ANALYZER_STATE_LOCATION_OVERRIDE:-$NED_WORKSPACE/.dartServer}"
export GRADLE_USER_HOME="${GRADLE_USER_HOME:-$NED_WORKSPACE/.gradle}"
export ANDROID_HOME="${ANDROID_HOME:-$NED_WORKSPACE/android-sdk}"
export ANDROID_USER_HOME="${ANDROID_USER_HOME:-$NED_WORKSPACE/.android}"
export FLUTTER_SUPPRESS_ANALYTICS=true
export DART_SUPPRESS_ANALYTICS=true
export CI=true
if [[ -x "$NED_WORKSPACE/jdk/bin/javac" ]]; then
  export JAVA_HOME="$NED_WORKSPACE/jdk"
  export PATH="$JAVA_HOME/bin:$PATH"
fi
export PATH="$NED_WORKSPACE/flutter/bin:$ANDROID_HOME/platform-tools:$ANDROID_HOME/cmdline-tools/latest/bin:$PATH"
