#!/usr/bin/env bash
# Codespaces 컨테이너 생성 시(postCreateCommand) 실행: Flutter + Android SDK 설치
set -euo pipefail

FLUTTER_HOME="${FLUTTER_HOME:-$HOME/flutter}"
ANDROID_HOME="${ANDROID_HOME:-$HOME/android-sdk}"
FLUTTER_CHANNEL="stable"
ANDROID_PLATFORM="android-35"
ANDROID_BUILD_TOOLS="35.0.0"
CMDLINE_TOOLS_ZIP="commandlinetools-linux-11076708_latest.zip"

echo "==> 시스템 패키지 설치"
sudo apt-get update
sudo apt-get install -y --no-install-recommends \
  curl git unzip xz-utils zip ca-certificates libglu1-mesa

echo "==> Android command-line tools 설치"
if [ ! -x "$ANDROID_HOME/cmdline-tools/latest/bin/sdkmanager" ]; then
  mkdir -p "$ANDROID_HOME/cmdline-tools"
  tmp="$(mktemp -d)"
  curl -fsSL -o "$tmp/tools.zip" "https://dl.google.com/android/repository/${CMDLINE_TOOLS_ZIP}"
  unzip -q "$tmp/tools.zip" -d "$tmp"
  rm -rf "$ANDROID_HOME/cmdline-tools/latest"
  mv "$tmp/cmdline-tools" "$ANDROID_HOME/cmdline-tools/latest"
  rm -rf "$tmp"
fi

export PATH="$ANDROID_HOME/cmdline-tools/latest/bin:$ANDROID_HOME/platform-tools:$PATH"

echo "==> Android SDK 패키지 설치 및 라이선스 동의"
yes | sdkmanager --sdk_root="$ANDROID_HOME" --licenses > /dev/null || true
sdkmanager --sdk_root="$ANDROID_HOME" \
  "platform-tools" \
  "platforms;${ANDROID_PLATFORM}" \
  "build-tools;${ANDROID_BUILD_TOOLS}"

echo "==> Flutter SDK 설치 (${FLUTTER_CHANNEL})"
if [ ! -x "$FLUTTER_HOME/bin/flutter" ]; then
  git clone --depth 1 -b "$FLUTTER_CHANNEL" https://github.com/flutter/flutter.git "$FLUTTER_HOME"
fi

export PATH="$FLUTTER_HOME/bin:$HOME/.pub-cache/bin:$PATH"

flutter config --no-analytics > /dev/null
dart --disable-analytics > /dev/null 2>&1 || true
flutter config --android-sdk "$ANDROID_HOME"
# Android(APK) + 웹 타깃을 사용합니다. 리눅스 데스크톱 타깃은 끕니다.
flutter config --enable-web --no-enable-linux-desktop > /dev/null || true

yes | flutter doctor --android-licenses > /dev/null || true
flutter precache --android --web

echo "==> 쉘 환경 변수 등록"
for rc in "$HOME/.bashrc" "$HOME/.zshrc"; do
  [ -f "$rc" ] || continue
  if ! grep -q "# flutter-env" "$rc"; then
    cat >> "$rc" <<EOF

# flutter-env
export FLUTTER_HOME="$FLUTTER_HOME"
export ANDROID_HOME="$ANDROID_HOME"
export ANDROID_SDK_ROOT="$ANDROID_HOME"
export PATH="\$PATH:$FLUTTER_HOME/bin:\$HOME/.pub-cache/bin:$ANDROID_HOME/cmdline-tools/latest/bin:$ANDROID_HOME/platform-tools"
EOF
  fi
done

# 프로젝트가 이미 있으면 의존성 받기
if [ -f "pubspec.yaml" ]; then
  flutter pub get
fi

echo "==> 설치 완료"
flutter doctor -v || true
