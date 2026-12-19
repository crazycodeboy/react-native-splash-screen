#!/usr/bin/env bash
# In the disposable RN 0.84 project, keep the same app source and native
# build directories across the 3.4.0 -> checkout upgrade.
set -euo pipefail
tests="$PWD/tests"
cd "$RUNNER_TEMP/app"
cp package.json "$RUNNER_TEMP/candidate.json"
npm install --save-exact --ignore-scripts --no-audit --no-fund react-native-splash-screen@3.4.0
node -e 'require("node:assert/strict").equal(require("./node_modules/react-native-splash-screen/package.json").version, "3.4.0")'
if [[ "$RUNNER_OS" == Linux ]]; then
  export JAVA_HOME="$JAVA_HOME_17_X64"
  (cd android && bash gradlew :app:assembleRelease -PreactNativeArchitectures=x86_64 --max-workers=2 --no-daemon)
  adb -e shell input keyevent KEYCODE_WAKEUP
  adb -e shell wm dismiss-keyguard
  adb -e install -r android/app/build/outputs/apk/release/app-release.apk
  python3 "$tests/android-release/smoke.py" --example
else
  (cd ios && pod install)
  grep -F 'react-native-splash-screen (3.4.0)' ios/Podfile.lock
fi
cp "$RUNNER_TEMP/candidate.json" package.json
npm install --ignore-scripts --no-audit --no-fund
node -e '
  const assert = require("node:assert/strict");
  const entry = require("./package-lock.json").packages["node_modules/react-native-splash-screen"];
  const source = require("./package.json").dependencies["react-native-splash-screen"];
  const bytes = require("node:fs").readFileSync(source.slice("file:".length));
  assert.equal(entry.integrity, "sha512-" + require("node:crypto").createHash("sha512").update(bytes).digest("base64"));
  assert.equal(require("./node_modules/react-native-splash-screen/package.json").codegenConfig.name, "rnsplashscreen");
'
echo "Upgraded 3.4.0 to the checkout archive in the same project"
