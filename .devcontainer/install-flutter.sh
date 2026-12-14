#!/usr/bin/env bash
set -euo pipefail
sudo apt-get update
sudo apt-get install -y curl git unzip xz-utils zip libglu1-mesa
if [ ! -d /opt/flutter/.git ]; then
  sudo git clone --depth 1 --branch stable https://github.com/flutter/flutter.git /opt/flutter
fi
sudo chown -R vscode:vscode /opt/flutter
/opt/flutter/bin/flutter config --enable-web
/opt/flutter/bin/flutter precache --web
/opt/flutter/bin/flutter doctor
