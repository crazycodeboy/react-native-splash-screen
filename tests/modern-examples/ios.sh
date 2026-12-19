#!/usr/bin/env bash
# Verify a real UIKit overlay is attached during startup and removed by JS.
set -euo pipefail
tests="$PWD/tests/modern-examples"
cd "$RUNNER_TEMP/app"
node --input-type=module <<'NODE'
import {existsSync, readFileSync, writeFileSync} from 'node:fs';
import assert from 'node:assert/strict';

// Instrument the disposable app's copy only. The JS fallback must not pass
// this check if React Native never constructs the generated TurboModule.
const turbo = process.env.RCT_NEW_ARCH_ENABLED !== '0';
const impl = 'node_modules/react-native-splash-screen/ios/RNSplashScreen.mm';
const native = readFileSync(impl, 'utf8');
const factory = 'return std::make_shared<facebook::react::NativeSplashScreenSpecJSI>(params);';
assert(native.includes(factory));
writeFileSync(impl, native.replace(factory,
  'setenv("RNSS_CODEGEN_PROBE", "yes", 1); ' + factory));

const swift = ['SceneDelegate', 'AppDelegate'].map(name => 'ios/HelloWorld/' + name + '.swift').find(existsSync);
let source = readFileSync(swift, 'utf8');
// On a separate cold launch, enter the legacy method immediately before
// creating the React factory. No JS instance can end the wait early.
if (process.env.RN_VERSION === '0.89.0') {
  const marker = '    dependencyProvider = RCTAppDependencyProvider()';
  assert(source.includes(marker));
  source = source.replace(marker, `
    let testDir = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
    if FileManager.default.fileExists(atPath: testDir.appendingPathComponent("rnss-wait").path) {
      let result = testDir.appendingPathComponent("rnss-elapsed")
      try! Data("entered".utf8).write(to: result, options: .atomic)
      let start = ProcessInfo.processInfo.systemUptime
      RNSplashScreen.show()
      let elapsed = ProcessInfo.processInfo.systemUptime - start
      try! Data(String(elapsed).utf8).write(to: result, options: .atomic)
    }
${marker}`);
}
const call = 'RNSplashScreen.showSplash("LaunchScreen", inRootView: window)';
assert(source.includes(call));
writeFileSync(swift, source.replace(call, `
      let before = window.subviews.count
      if ProcessInfo.processInfo.arguments.contains("rnss-repeat") {
        RNSplashScreen.showSplash("MissingResource", inRootView: window)
        precondition(window.subviews.count == before)
        RNSplashScreen.showSplash("Repeat", inRootView: window, allowRedisplay: true)
      } else {
        ${call}
      }
      precondition(window.subviews.count == before + 1)
      let overlay = window.subviews.last!
      if ProcessInfo.processInfo.arguments.contains("rnss-check-overlay") {
        DispatchQueue.main.asyncAfter(deadline: .now() + 8) {
          precondition(overlay.superview == nil && window.rootViewController != nil)
          precondition((getenv("RNSS_CODEGEN_PROBE") != nil) == ${turbo}, "Unexpected TurboModule registration")
          RNSSCheckOverlays(window) {
            let file = FileManager.default.temporaryDirectory.appendingPathComponent("rnss-passed")
            try! Data("ok".utf8).write(to: file, options: .atomic)
          }
        }
      }`));
const js = readFileSync('App.js', 'utf8');
assert(js.includes('SplashScreen.hide();'));
const press = 'onPress={() => setTaps(count => count + 1)}';
assert(js.includes(press));
const detail = 'Tap below to check that the splash is gone.';
assert(js.includes(detail));
writeFileSync('App.js', "import {AppState} from 'react-native';\n" + js.replace('SplashScreen.hide();',
  `if (!!global.nativeFabricUIManager !== ${turbo}) throw new Error("Unexpected renderer");\n    SplashScreen.hide();`)
  .replace(detail, "{'Resumed ' + resumes}")
  .replace('  return (', `  const [resumes, setResumes] = useState(0);
  useEffect(() => {
    let backgrounded = false;
    const listener = AppState.addEventListener('change', state => {
      if (state === 'background') backgrounded = true;
      if (state === 'active' && backgrounded) {
        backgrounded = false;
        setResumes(count => count + 1);
      }
    });
    return () => listener.remove();
  }, []);
  return (`)
  .replace(press, `onPress={() => {
          if (taps === 2) {
            SplashScreen.show();
            SplashScreen.show();
            const subscription = AppState.addEventListener('change', state => {
              if (state === 'active') {
                subscription.remove();
                SplashScreen.hide();
              }
            });
          }
          setTaps(count => count + 1);
        }}`));
NODE

cd ios
cp "$tests/LaunchTests.swift" "$tests/OverlayChecks.m" "$tests/Repeat.storyboard" .
cp Repeat.storyboard Dual.storyboard
cp HelloWorld/LaunchScreen.xib Dual.xib
echo 'void RNSSCheckOverlays(UIWindow *window, void (^completion)(void));' >> HelloWorld/Bridging-Header.h
printf '\n' >> Podfile
cat "$tests/ui-tests.rb" >> Podfile
# Keep each template's dependency defaults. The optional 0.81.0 prebuild
# runs a copy command that fails during pod install on macOS 26.
export RCT_NEW_ARCH_ENABLED="${RCT_NEW_ARCH_ENABLED:-1}"
if [[ "$RN_VERSION" == 0.84.0 ]]; then
  # Exercise the template default without forcing the architecture via env.
  (unset RCT_NEW_ARCH_ENABLED && pod install)
  installed=$(node -p 'require("../node_modules/react-native-splash-screen/package.json").version')
  grep -F "react-native-splash-screen ($installed)" Podfile.lock
else
  pod install
fi
if [[ "$RCT_NEW_ARCH_ENABLED" == 0 ]]; then
  # Also build the standalone project shipped for legacy manual linking.
  xcodebuild -quiet -project ../node_modules/react-native-splash-screen/ios/SplashScreen.xcodeproj \
    -target SplashScreen -configuration Release -sdk iphonesimulator \
    ARCHS=arm64 IPHONEOS_DEPLOYMENT_TARGET=15.1 CLANG_CXX_LANGUAGE_STANDARD=c++20 \
    HEADER_SEARCH_PATHS="$PWD/Pods/Headers/Public/React-Core $PWD/Pods/Headers/Public" \
    CONFIGURATION_BUILD_DIR="$RUNNER_TEMP/manual-products" OBJROOT="$RUNNER_TEMP/manual-objects"
  test -s "$RUNNER_TEMP/manual-products/libSplashScreen.a"
  echo "Manual iOS static library built against the legacy headers"
fi
udid=$(xcrun simctl list devices available -j | node -e '
  const devices = JSON.parse(require("fs").readFileSync(0, "utf8")).devices;
  const runtime = process.env.SIMULATOR_RUNTIME;
  const device = Object.entries(devices)
    .filter(([key]) => !runtime || key.endsWith("." + runtime))
    .flatMap(([, list]) => list).find(d => d.name.startsWith("iPhone"));
  if (!device) throw Error("No iPhone simulator installed");
  console.log(device.udid)')
build="$RUNNER_TEMP/DerivedData"
if ! xcodebuild test -workspace HelloWorld.xcworkspace -scheme LaunchTests -configuration Release \
  -destination "platform=iOS Simulator,id=$udid" -derivedDataPath "$build" \
  -parallel-testing-enabled NO -resultBundlePath "$RUNNER_TEMP/Launch.xcresult" \
  ONLY_ACTIVE_ARCH=YES SWIFT_ENABLE_EXPLICIT_MODULES=NO -quiet; then
  xcrun xcresulttool get test-results summary --path "$RUNNER_TEMP/Launch.xcresult" || true
  xcrun xcresulttool get test-results tests --path "$RUNNER_TEMP/Launch.xcresult" || true
  exit 1
fi
xcrun xcresulttool get test-results summary --path "$RUNNER_TEMP/Launch.xcresult" | node -e '
  const summary = JSON.parse(require("fs").readFileSync(0, "utf8"));
  require("node:assert/strict").equal(summary.passedTests, 2);
  console.log("XIB launch and storyboard redisplay passed on cold launch and resume")'
app="$build/Build/Products/Release-iphonesimulator/HelloWorld.app"
bundle=$(/usr/libexec/PlistBuddy -c 'Print :CFBundleIdentifier' "$app/Info.plist")
xcrun simctl bootstatus "$udid" -b
xcrun simctl install "$udid" "$app"
container=$(xcrun simctl get_app_container "$udid" "$bundle" data)
test -n "$container" && test -d "$container" || exit 1
rm -f "$container/tmp/rnss-passed" "$container/Documents/rnss-wait" "$container/Documents/rnss-elapsed"
xcrun simctl launch --terminate-running-process --stderr="$RUNNER_TEMP/overlay.log" "$udid" "$bundle" rnss-check-overlay
for attempt in {1..30}; do
  if [[ -f "$container/tmp/rnss-passed" ]]; then
    echo "Launch overlay, XIB priority, host replacement, delayed hide, load error and weak host checks passed"
    if [[ "$RCT_NEW_ARCH_ENABLED" == 1 ]]; then
      echo "NativeSplashScreenSpecJSI factory confirmed in running app"
    else
      echo "Legacy bridge confirmed without TurboModule registration"
    fi
    if [[ "$RN_VERSION" == "0.89.0" ]]; then
      xcrun simctl terminate "$udid" "$bundle"
      mkdir -p "$container/Documents"
      touch "$container/Documents/rnss-wait"
      result="$container/Documents/rnss-elapsed"
      xcrun simctl launch "$udid" "$bundle"
      for retry in {1..30}; do
        if [[ -f "$result" && "$(cat "$result")" != entered ]]; then
          node -e '
            const elapsed = Number(process.argv[1]);
            console.log("Legacy launch returned before JS started after", elapsed, "seconds");
            require("node:assert/strict")(elapsed >= 1.9 && elapsed < 5);
          ' "$(cat "$result")"
          exit 0
        fi
        sleep 1
      done
      if [[ -f "$result" ]]; then
        echo "Legacy test entered show but recorded no return" >&2
      else
        echo "The second launch never reached the legacy test" >&2
      fi
      exit 1
    fi
    exit 0
  fi
  sleep 1
done
echo "The app did not confirm removal of its launch overlay" >&2
grep -E 'Splash regression|Precondition failed|Fatal error|uncaught exception' "$RUNNER_TEMP/overlay.log" || true
exit 1
