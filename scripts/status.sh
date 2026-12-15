#!/usr/bin/env bash
set -euo pipefail
export ANDROID_HOME=/opt/android-sdk
export PATH="$ANDROID_HOME/platform-tools:$PATH"

echo "=== Host ==="
free -h
df -h /workspaces
echo
echo "=== Android devices ==="
adb devices -l
echo
echo "=== Android boot state ==="
adb shell getprop sys.boot_completed 2>/dev/null || true
echo
echo "=== Services ==="
for p in 5901 6080 61208 7681; do
  if (echo >/dev/tcp/127.0.0.1/$p) >/dev/null 2>&1; then
    echo "$p: listening"
  else
    echo "$p: not listening"
  fi
done
