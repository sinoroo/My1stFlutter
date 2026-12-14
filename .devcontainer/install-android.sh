#!/usr/bin/env bash
set -euo pipefail
# Run as the Codespaces vscode user; sudo is available in the base image.
FLUTTER_DIR=/opt/flutter
ANDROID_HOME=/opt/android-sdk
CMDLINE_TOOLS_REV=11076708
ANDROID_API=35
BUILD_TOOLS=35.0.0
sudo apt-get update
sudo apt-get install -y curl git unzip xz-utils zip libglu1-mesa
if [ ! -f "$FLUTTER_DIR/bin/flutter" ]; then
  sudo git clone --depth 1 --branch stable https://github.com/flutter/flutter.git "$FLUTTER_DIR"
fi
sudo mkdir -p "$ANDROID_HOME/cmdline-tools"
sudo chown -R "$(id -u):$(id -g)" "$FLUTTER_DIR" "$ANDROID_HOME"
if [ ! -x "$ANDROID_HOME/cmdline-tools/latest/bin/sdkmanager" ]; then
  tmpdir=$(mktemp -d)
  trap 'rm -rf "$tmpdir"' EXIT
  curl -fL --retry 3 -o "$tmpdir/tools.zip" "https://dl.google.com/android/repository/commandlinetools-linux-${CMDLINE_TOOLS_REV}_latest.zip"
  unzip -q "$tmpdir/tools.zip" -d "$tmpdir"
  mv "$tmpdir/cmdline-tools" "$ANDROID_HOME/cmdline-tools/latest"
fi
export ANDROID_HOME ANDROID_SDK_ROOT="$ANDROID_HOME"
export PATH="$FLUTTER_DIR/bin:$ANDROID_HOME/cmdline-tools/latest/bin:$ANDROID_HOME/platform-tools:$PATH"
yes | sdkmanager --licenses >/dev/null || test "${PIPESTATUS[1]}" -eq 0
sdkmanager --install "platform-tools" "platforms;android-${ANDROID_API}" "build-tools;${BUILD_TOOLS}"
flutter config --android-sdk "$ANDROID_HOME"
flutter precache --android
flutter doctor -v
