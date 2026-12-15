#!/usr/bin/env bash
set -euo pipefail

export ANDROID_HOME=/opt/android-sdk
export ANDROID_SDK_ROOT="$ANDROID_HOME"
export PATH="$ANDROID_HOME/cmdline-tools/latest/bin:$ANDROID_HOME/platform-tools:$ANDROID_HOME/emulator:$PATH"

mkdir -p .data/android .data/avd .data/logs
export ANDROID_USER_HOME="$PWD/.data/android"
export ANDROID_AVD_HOME="$PWD/.data/avd"

echo "Accepting Android SDK licenses..."
yes | sdkmanager --licenses >/dev/null 2>&1 || true

echo "Installing Android SDK packages (Google Play image)..."
sdkmanager \
  "platform-tools" \
  "emulator" \
  "platforms;android-35" \
  "system-images;android-35;google_apis_playstore;x86_64"

if ! avdmanager list avd | grep -q "Name: MyAFK"; then
  echo "Creating MyAFK AVD..."
  echo no | avdmanager create avd \
    --name MyAFK \
    --package "system-images;android-35;google_apis_playstore;x86_64" \
    --device "pixel_2" \
    --force
fi

AVD_CONFIG="$ANDROID_AVD_HOME/MyAFK.avd/config.ini"
mkdir -p "$(dirname "$AVD_CONFIG")"
cat >> "$AVD_CONFIG" <<'EOF'

# MyAFK tuned profile
hw.ramSize=6144
hw.cpu.ncore=4
hw.lcd.width=720
hw.lcd.height=1280
hw.lcd.density=320
disk.dataPartition.size=40G
sdcard.size=4096M
hw.gpu.enabled=yes
hw.gpu.mode=swiftshader
hw.audioInput=no
hw.audioOutput=no
EOF

echo
echo "MyAFK setup complete."
echo "Persistent emulator data: $PWD/.data/"
echo "Start it with: ./scripts/start.sh"
