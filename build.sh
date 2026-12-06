#!/bin/bash

mkdir -p .toolchain/jdk17 .toolchain/android-sdk/cmdline-tools

# 1. JDK 17 (Temurin 17 Linux x64 - URL ggf. von adoptium.net prüfen)
curl -fL "https://api.adoptium.net/v3/binary/latest/17/ga/linux/x64/jdk/hotspot/normal/eclipse?project=jdk" -o /tmp/jdk17.tar.gz
tar -xzf /tmp/jdk17.tar.gz -C .toolchain/jdk17 --strip-components=1

# 2. Android Command-Line Tools (Linux)
curl -fL "https://dl.google.com/android/repository/commandlinetools-linux-11076708_latest.zip" -o /tmp/cmdtools.zip
unzip -q /tmp/cmdtools.zip -d .toolchain/android-sdk/cmdline-tools
mv .toolchain/android-sdk/cmdline-tools/cmdline-tools .toolchain/android-sdk/cmdline-tools/latest

# 3. SDK-Pakete & NDK ins Projektverzeichnis installieren
SDKMANAGER=".toolchain/android-sdk/cmdline-tools/latest/bin/sdkmanager"
yes | "$SDKMANAGER" --sdk_root="$(pwd)/.toolchain/android-sdk" --licenses >/dev/null
"$SDKMANAGER" --sdk_root="$(pwd)/.toolchain/android-sdk" \
  "platform-tools" \
  "platforms;android-34" \
  "build-tools;34.0.0" \
  "ndk;26.1.10909125"

mkdir -p .toolchain/home
export HOME="$(pwd)/.toolchain/home"

export JAVA_HOME="$(pwd)/.toolchain/jdk17"
export ANDROID_HOME="$(pwd)/.toolchain/android-sdk"
export ANDROID_SDK_ROOT="$ANDROID_HOME"
export ANDROID_NDK_HOME="$(echo "$ANDROID_HOME"/ndk/* | awk '{print $1}')"
export PATH="$JAVA_HOME/bin:$ANDROID_HOME/platform-tools:$ANDROID_HOME/cmdline-tools/latest/bin:$PATH"

./android/build.sh
