#!/usr/bin/env bash
# Run from the checkout root with an empty work directory outside the repo.
set -euo pipefail
fixture="$PWD/tests/android-release"
mkdir "$1"
work=$(cd "$1" && pwd)
archive=$(npm pack --silent --ignore-scripts --pack-destination "$work")
cd "$work"
mv "$archive" splash.tgz
template=$(npm pack --silent --ignore-scripts @react-native-community/template@0.75.4)
echo "7871755e34e3b9c04aeafb7ca9408437aa2d85baf322c3eb6a76a97ee513190a  $template" | sha256sum -c -
tar -xzf "$template" --strip-components=2 package/template
cp "$fixture"/{package.json,App.js} .
rm App.tsx
main=android/app/src/main
cp "$fixture/MainActivity.kt" "$main/java/com/helloworld/"
mkdir -p "$main/res/layout"
cp "$fixture/launch_screen.xml" "$main/res/layout/"
cp "$fixture/theme.xml" "$main/res/values/"
npm install --ignore-scripts --no-audit --no-fund

cd android
wrapper=gradle/wrapper/gradle-wrapper.properties
sed -i 's/gradle-8.8-all.zip/gradle-8.8-bin.zip/' "$wrapper"
echo 'distributionSha256Sum=a4b4158601f8636cdeeab09bd76afb640030bb5b144aafe261a5e8af027dc612' >> "$wrapper"
bash gradlew :app:assembleRelease -PreactNativeArchitectures=x86_64 --max-workers=2 --no-daemon
