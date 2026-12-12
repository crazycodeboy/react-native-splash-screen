#!/usr/bin/env bash
# Verify a real UIKit overlay is attached during startup and removed by JS.
set -euo pipefail
cd "$RUNNER_TEMP/app"
node --input-type=module <<'NODE'
import {existsSync, readFileSync, writeFileSync} from 'node:fs';
import assert from 'node:assert/strict';

const swift = ['SceneDelegate', 'AppDelegate'].map(name => 'ios/HelloWorld/' + name + '.swift').find(existsSync);
const source = readFileSync(swift, 'utf8');
// The 0.89 checkout starts React in SceneDelegate. On a separate cold
// launch, call the legacy entry point before React or JS can hide it.
if (process.env.RN_VERSION === '0.89.0') {
  const app = 'ios/HelloWorld/AppDelegate.swift';
  const delegate = readFileSync(app, 'utf8');
  const marker = '    true\n';
  assert(delegate.includes(marker));
  writeFileSync(app, delegate.replace(marker, `    if ProcessInfo.processInfo.arguments.contains("--test-legacy-wait") {
      let start = ProcessInfo.processInfo.systemUptime
      RNSplashScreen.show()
      let elapsed = ProcessInfo.processInfo.systemUptime - start
      precondition(elapsed >= 1.9 && elapsed < 5)
      let flag = FileManager.default.temporaryDirectory.appendingPathComponent("rnss-legacy-returned")
      try! Data("ok".utf8).write(to: flag, options: .atomic)
    }
    return true
`));
}
const call = 'RNSplashScreen.showSplash("LaunchScreen", inRootView: window)';
assert(source.includes(call));
writeFileSync(swift, source.replace(call, `
      let before = window.subviews.count
      ${call}
      precondition(window.subviews.count == before + 1)
      let overlay = window.subviews.last!
      DispatchQueue.main.asyncAfter(deadline: .now() + 8) {
        precondition(overlay.superview == nil && window.rootViewController != nil)
        let file = FileManager.default.temporaryDirectory.appendingPathComponent("rnss-passed")
        try! Data("ok".utf8).write(to: file, options: .atomic)
      }`));
const js = readFileSync('App.js', 'utf8');
assert(js.includes('SplashScreen.hide();'));
writeFileSync('App.js', js.replace('SplashScreen.hide();',
  'if (!global.nativeFabricUIManager) throw new Error("Expected Fabric");\n    SplashScreen.hide();'));
NODE

cd ios
# Keep each template's dependency defaults. The optional 0.81.0 prebuild
# runs a copy command that fails during pod install on macOS 26.
export RCT_NEW_ARCH_ENABLED=1
pod install
udid=$(xcrun simctl list devices available -j | node -e '
  const devices = JSON.parse(require("fs").readFileSync(0, "utf8")).devices;
  const runtime = process.env.SIMULATOR_RUNTIME;
  const device = Object.entries(devices)
    .filter(([key]) => !runtime || key.endsWith("." + runtime))
    .flatMap(([, list]) => list).find(d => d.name.startsWith("iPhone"));
  if (!device) throw Error("No iPhone simulator installed");
  console.log(device.udid)')
build="$RUNNER_TEMP/DerivedData"
xcodebuild -workspace HelloWorld.xcworkspace -scheme HelloWorld -configuration Release \
  -destination "platform=iOS Simulator,id=$udid" -derivedDataPath "$build" \
  CODE_SIGNING_ALLOWED=NO ONLY_ACTIVE_ARCH=YES SWIFT_ENABLE_EXPLICIT_MODULES=NO -quiet
app="$build/Build/Products/Release-iphonesimulator/HelloWorld.app"
bundle=$(/usr/libexec/PlistBuddy -c 'Print :CFBundleIdentifier' "$app/Info.plist")
xcrun simctl bootstatus "$udid" -b
xcrun simctl install "$udid" "$app"
container=$(xcrun simctl get_app_container "$udid" "$bundle" data)
xcrun simctl launch "$udid" "$bundle"
for attempt in {1..30}; do
  if [[ -f "$container/tmp/rnss-passed" ]]; then
    echo "Release app launched, splash attached and removed on Fabric"
    if [[ "$RN_VERSION" == "0.89.0" ]]; then
      xcrun simctl terminate "$udid" "$bundle"
      xcrun simctl launch "$udid" "$bundle" --test-legacy-wait
      for retry in {1..15}; do
        if [[ -f "$container/tmp/rnss-legacy-returned" ]]; then
          echo "Legacy launch returned before JS started"
          exit 0
        fi
        sleep 1
      done
      echo "Legacy launch did not return within the test window" >&2
      exit 1
    fi
    exit 0
  fi
  sleep 1
done
echo "The app did not confirm removal of its launch overlay" >&2
exit 1
