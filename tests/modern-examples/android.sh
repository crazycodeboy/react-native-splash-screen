#!/usr/bin/env bash
# Adapt only the disposable example for the duplicate-show smoke test.
set -euo pipefail
app="$RUNNER_TEMP/app"
main="$app/android/app/src/main"
activity="$main/java/com/helloworld/MainActivity.kt"
cp tests/android-release/launch_screen.xml "$main/res/layout/"
cp tests/android-release/App.js "$app/"
sed -i '/^class MainActivity : ReactActivity() {/a\
  override fun onNewIntent(intent: android.content.Intent) {\
    super.onNewIntent(intent)\
    if (intent.getBooleanExtra("recreate", false)) recreate()\
  }' "$activity"
sed -i '/^export default function App()/i if (!global.nativeFabricUIManager) throw new Error("Expected Fabric");' "$app/App.js"
cd "$app/android"
export JAVA_HOME="$JAVA_HOME_17_X64"
bash gradlew :app:assembleRelease -PreactNativeArchitectures=x86_64 --max-workers=2 --no-daemon
adb -e install app/build/outputs/apk/release/app-release.apk
