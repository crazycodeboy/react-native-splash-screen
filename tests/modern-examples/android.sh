#!/usr/bin/env bash
# Run the generated app before adapting it for the duplicate-show regression.
set -euo pipefail
app="$RUNNER_TEMP/app"
main="$app/android/app/src/main"
activity="$main/java/com/helloworld/MainActivity.kt"
export JAVA_HOME="$JAVA_HOME_17_X64"

build_and_install() (
  cd "$app/android"
  bash gradlew :app:assembleRelease -PreactNativeArchitectures=x86_64 --max-workers=2 --no-daemon
  adb -e shell input keyevent KEYCODE_WAKEUP
  adb -e shell wm dismiss-keyguard
  adb -e install -r app/build/outputs/apk/release/app-release.apk
)

build_and_install
# A working interop fallback alone must not count as a Codegen pass.
test -s "$app/node_modules/react-native-splash-screen/android/build/generated/source/codegen/java/org/devio/rn/splashscreen/NativeSplashScreenSpec.java"
python3 tests/android-release/smoke.py --example

cp tests/android-release/launch_screen.xml "$main/res/layout/"
cp tests/android-release/App.js "$app/"
sed -i '/^class MainActivity : ReactActivity() {/a\
  override fun onNewIntent(intent: android.content.Intent) {\
    super.onNewIntent(intent)\
    if (intent.getBooleanExtra("recreate", false)) recreate()\
  }' "$activity"
sed -i '/^export default function App()/i if (!global.nativeFabricUIManager) throw new Error("Expected Fabric");' "$app/App.js"
build_and_install
