#!/usr/bin/env bash
# GitHub-hosted Linux runner only. Start an isolated emulator for the release APK.
set -eu
export ANDROID_USER_HOME="$RUNNER_TEMP/.android"
export ANDROID_AVD_HOME="$ANDROID_USER_HOME/avd"
mkdir -p "$ANDROID_AVD_HOME"
export PATH="$ANDROID_HOME/platform-tools:$ANDROID_HOME/emulator:$PATH"
echo "$ANDROID_HOME/platform-tools" >> "$GITHUB_PATH"
manager=$(find "$ANDROID_HOME/cmdline-tools" -type f -name sdkmanager -print -quit)
test -x "$manager"
image='system-images;android-35;default;x86_64'
"$manager" --sdk_root="$ANDROID_HOME" "$image" emulator
echo no | "$(dirname "$manager")/avdmanager" create avd -n rnss -k "$image" -d pixel_2
emulator -list-avds | tee "$RUNNER_TEMP/avds"
grep -Fx rnss "$RUNNER_TEMP/avds"
sudo chown "$USER" /dev/kvm
adb start-server
emulator @rnss -no-window -no-snapshot -no-audio -no-boot-anim -gpu software -cores 2 -memory 2048 > "$RUNNER_TEMP/emulator.log" 2>&1 < /dev/null &
pid=$!
trap 'tail -60 "$RUNNER_TEMP/emulator.log"' ERR
timeout 180 bash -c 'until adb -e shell getprop sys.boot_completed 2>/dev/null | grep -q 1; do kill -0 "$1" || exit 1; sleep 2; done' _ "$pid"
adb -e shell input keyevent KEYCODE_WAKEUP
adb -e shell wm dismiss-keyguard
