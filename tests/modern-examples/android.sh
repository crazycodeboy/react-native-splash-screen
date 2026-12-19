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

# Test the legacy switch on 0.81, and a modern app without the obsolete
# switch on 0.84. The 0.89 template is exercised unmodified.
if [[ "$EXPECT_TURBO" == 0 ]]; then
  sed -i 's/^newArchEnabled=true$/newArchEnabled=false/' "$app/android/gradle.properties"
elif [[ "$RN_VERSION" == 0.84.0 ]]; then
  sed -i '/^newArchEnabled=/d' "$app/android/gradle.properties"
fi
build_and_install
# A working interop fallback alone must not count as a Codegen pass.
spec="$app/node_modules/react-native-splash-screen/android/build/generated/source/codegen/java/org/devio/rn/splashscreen/NativeSplashScreenSpec.java"
if [[ "$EXPECT_TURBO" == 1 ]]; then
  test -s "$spec"
else
  test ! -e "$spec"
fi
python3 tests/android-release/smoke.py --example

cp tests/android-release/launch_screen.xml "$main/res/layout/"
cp tests/android-release/App.js "$app/"
sed -i '/^class MainActivity : ReactActivity() {/a\
  override fun onNewIntent(intent: android.content.Intent) {\
    super.onNewIntent(intent)\
    if (intent.getBooleanExtra("recreate", false)) recreate()\
  }' "$activity"
sed -i "/^export default function App()/i if (Number(!!global.nativeFabricUIManager) !== $EXPECT_TURBO) throw new Error('Unexpected renderer');" "$app/App.js"
# Check the actual class in the installed APK even if JS interop works.
sed -i "/SplashScreen.show(this)/i\    check(com.facebook.react.turbomodule.core.interfaces.TurboModule::class.java.isAssignableFrom(org.devio.rn.splashscreen.SplashScreenModule::class.java) == ($EXPECT_TURBO == 1))" "$activity"
grep -q 'check(com.facebook.react.turbomodule' "$activity"
build_and_install
