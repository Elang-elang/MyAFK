#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

export ANDROID_HOME=/opt/android-sdk
export ANDROID_SDK_ROOT="$ANDROID_HOME"
export PATH="$ANDROID_HOME/platform-tools:$ANDROID_HOME/emulator:$PATH"
export ANDROID_USER_HOME="$ROOT/.data/android"
export ANDROID_AVD_HOME="$ROOT/.data/avd"
export DISPLAY=:0
export ANDROID_I_WANT_MY_TCG=yes

mkdir -p .data/logs .data/android .data/avd

if [[ -z "${MYAFK_PASSWORD:-}" ]]; then
  echo "Set MYAFK_PASSWORD first:"
  echo "  export MYAFK_PASSWORD='use-a-long-random-password'"
  exit 1
fi

if pgrep -f "Xvfb :0" >/dev/null; then
  echo "Xvfb already running."
else
  Xvfb :0 -screen 0 900x1600x24 -ac -nolisten tcp >.data/logs/xvfb.log 2>&1 &
fi

sleep 2

if ! pgrep -x x11vnc >/dev/null; then
  x11vnc -display :0 -forever -shared -rfbport 5901 \
    -passwd "$MYAFK_PASSWORD" -noxdamage \
    >.data/logs/x11vnc.log 2>&1 &
fi

if ! pgrep -f "websockify.*6080" >/dev/null; then
  websockify --web=/usr/share/novnc 6080 localhost:5901 \
    >.data/logs/novnc.log 2>&1 &
fi

if ! pgrep -f "glances.*61208" >/dev/null; then
  glances -w -B 0.0.0.0 -p 61208 \
    >.data/logs/glances.log 2>&1 &
fi

if ! pgrep -f "ttyd.*7681" >/dev/null; then
  ttyd -p 7681 -c "myafk:$MYAFK_PASSWORD" -W bash \
    >.data/logs/ttyd.log 2>&1 &
fi

if adb devices | grep -q "emulator-5554"; then
  echo "An Android emulator is already connected."
  exit 0
fi

echo "Starting Android Emulator. Software CPU emulation may be slow."
emulator -avd MyAFK \
  -accel off \
  -gpu swiftshader \
  -no-audio \
  -no-boot-anim \
  -no-snapshot \
  -memory 6144 \
  -cores 4 \
  -partition-size 4096 \
  -camera-back none \
  -camera-front none \
  >.data/logs/emulator.log 2>&1 &

EMU_PID=$!
echo "$EMU_PID" > .data/emulator.pid

echo "Waiting for Android boot..."
for i in $(seq 1 180); do
  if adb shell getprop sys.boot_completed 2>/dev/null | tr -d '\r' | grep -q '^1$'; then
    echo "Android is ready."
    break
  fi
  sleep 5
done

echo
echo "MyAFK services:"
echo "  noVNC:        forwarded port 6080"
echo "  VNC:          forwarded port 5901"
echo "  System stats: forwarded port 61208"
echo "  Web terminal: forwarded port 7681"
echo "Emulator log: .data/logs/emulator.log"
wait "$EMU_PID"
