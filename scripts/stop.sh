#!/usr/bin/env bash
set -euo pipefail
export ANDROID_HOME=/opt/android-sdk
export PATH="$ANDROID_HOME/platform-tools:$PATH"

adb emu kill || true
pkill -x x11vnc || true
pkill -f "websockify.*6080" || true
pkill -f "glances.*61208" || true
pkill -f "ttyd.*7681" || true
pkill -f "Xvfb :0" || true
echo "MyAFK processes stopped. Emulator data remains in .data/."
