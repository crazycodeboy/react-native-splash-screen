<h1 align="center"><img src="https://raw.githubusercontent.com/crazycodeboy/react-native-splash-screen/eb32285d5e3c23cb3ae3e34877fcf036ddd95180/screenshot/readme/sunrise.webp" width="60" align="middle" alt="">React Native Splash Screen</h1>

<p align="center">
  Easily manage splash screens on Android and iOS and reduce white flashes at startup.<br>
  <strong>English</strong>&ensp;·&ensp;<a href="./README.zh.md" title="切换到简体中文">简体中文</a>
</p>

<p align="center">
  <a href="https://www.npmjs.com/package/react-native-splash-screen"><img src="https://img.shields.io/npm/v/react-native-splash-screen.svg?color=f48924" alt="npm version"></a>
  <a href="https://github.com/crazycodeboy/react-native-splash-screen/actions/workflows/modern-examples.yml"><img src="https://img.shields.io/github/actions/workflow/status/crazycodeboy/react-native-splash-screen/modern-examples.yml?event=pull_request&amp;label=examples" alt="Android and iOS example checks"></a>
  <a href="https://github.com/crazycodeboy/react-native-splash-screen/blob/master/LICENSE"><picture><source media="(max-width: 370px)" srcset="https://img.shields.io/badge/MIT-1478da.svg"><img src="https://img.shields.io/badge/license-MIT-1478da.svg" alt="MIT license"></picture></a>
  <a href="https://github.com/crazycodeboy/react-native-splash-screen" title="Click Star at the top of the repository"><img alt="Star this project on GitHub" src="https://img.shields.io/github/stars/crazycodeboy/react-native-splash-screen?label=%E2%98%85%20Star&amp;style=flat&amp;labelColor=253547&amp;color=FFD258"></a>
  <a href="https://github.com/crazycodeboy" title="Open @crazycodeboy’s profile and click Follow"><picture><source media="(max-width: 359px)" srcset="https://img.shields.io/github/followers/crazycodeboy?label=Follow&amp;style=flat&amp;labelColor=07599E&amp;color=72CFFA">
    <img alt="Follow @crazycodeboy" src="https://img.shields.io/github/followers/crazycodeboy?label=Follow%20%40crazycodeboy&amp;style=flat&amp;logo=github&amp;logoColor=white&amp;labelColor=07599E&amp;color=72CFFA"></picture></a>
</p>

<picture>
  <source media="(max-width: 600px)" srcset="https://raw.githubusercontent.com/crazycodeboy/react-native-splash-screen/eb32285d5e3c23cb3ae3e34877fcf036ddd95180/screenshot/readme/first-tap-mobile.webp">
  <img src="https://raw.githubusercontent.com/crazycodeboy/react-native-splash-screen/eb32285d5e3c23cb3ae3e34877fcf036ddd95180/screenshot/readme/first-tap.webp" alt="The demo opens with Hello, reveals Welcome home, then registers the first tap as Taps 0 changes to Taps 1.">
</picture>

<p align="center">
  <a href="https://github.com/crazycodeboy/react-native-splash-screen/blob/bfe67899bc1e1e7d9a0b3ecf817a7b77099341b5/docs/project-stats.md#github-topic-rankings"><img src="https://raw.githubusercontent.com/crazycodeboy/react-native-splash-screen/bfe67899bc1e1e7d9a0b3ecf817a7b77099341b5/screenshot/readme/badges/splashscreen.svg" width="262" alt="#1 of 526 by stars in the GitHub splashscreen topic, 2026" title="First of 526 public repositories — see topic rankings"></a>
  <a href="https://github.com/crazycodeboy/react-native-splash-screen/blob/bfe67899bc1e1e7d9a0b3ecf817a7b77099341b5/docs/project-stats.md#github-topic-rankings"><img src="https://raw.githubusercontent.com/crazycodeboy/react-native-splash-screen/bfe67899bc1e1e7d9a0b3ecf817a7b77099341b5/screenshot/readme/badges/react-native.svg" width="262" alt="Top 0.2% by stars in the GitHub React Native topic, 2026" title="94th of 70,138 public non-fork repositories — view the calculation"></a>
  <a href="https://github.com/crazycodeboy/react-native-splash-screen/blob/bfe67899bc1e1e7d9a0b3ecf817a7b77099341b5/docs/project-stats.md#npm-downloads"><img src="https://raw.githubusercontent.com/crazycodeboy/react-native-splash-screen/bfe67899bc1e1e7d9a0b3ecf817a7b77099341b5/screenshot/readme/badges/npm.svg" width="262" alt="Over 42 million npm downloads" title="42,964,906 downloads — see yearly totals"></a>
</p>

> 🤖 **Using Claude Code, Codex, or Cursor with React Native?** Try our open-source **[awesome-mobile-agent-skills](https://github.com/crazycodeboy/awesome-mobile-agent-skills)** — New Architecture readiness checks, native bridge &amp; splash guardrails, bundle size diet, and App Store/Play preflight (`npx skills add crazycodeboy/awesome-mobile-agent-skills`).

<a name="getting-started"></a>
<a name="installation"></a>

## Quick start

```sh
npm install react-native-splash-screen
```

[3.5.0 migration guide](#upgrade) · New Architecture and legacy bridge

[Android](#android-launch-layout) · [iOS](#ios) · [Expo](#native-setup) · [Run demo](#examples)

## How it works

![The native splash covers the React screen until SplashScreen.hide() removes the overlay.](https://raw.githubusercontent.com/crazycodeboy/react-native-splash-screen/eb32285d5e3c23cb3ae3e34877fcf036ddd95180/screenshot/readme/how-it-works.webp)

Native code shows the splash while JavaScript loads. Once your first screen is usable, [call `SplashScreen.hide()`](#usage). If loading fails, hide the splash on the error screen so the user can retry.

[Why Android showed the home screen but ignored taps](https://github.com/crazycodeboy/react-native-splash-screen/blob/master/docs/android-startup.md)<br>
[Follow @crazycodeboy](https://github.com/crazycodeboy) for React Native debugging notes.

[Compatibility](#compatibility) · [Troubleshooting](#troubleshooting) · [API](#api) · [Upgrade](#upgrade) · [Releases](https://github.com/crazycodeboy/react-native-splash-screen/releases)

## Native setup

This guide assumes an `android/` or `ios/` project folder. Expo Go cannot load this native module. Expo projects need a [development build](https://docs.expo.dev/develop/development-builds/introduction/) with native configuration.

Make sure your app runs before making changes. Run the [install command](#quick-start) from the app root, next to `package.json`, then check the version.

```sh
npm ls react-native-splash-screen --depth=0
```

Starting with 3.3.4, the package includes starter layouts for Android (XML) and iOS (XIB). Copy the one you need into your project before editing it. For older versions, the steps below include the XML and a downloadable XIB.

Projects with autolinking register the module automatically. On iOS, also install Pods before building. After any native change, rebuild the app. Fast Refresh only updates JS. [Upgrading?](#upgrade)

<details>
<summary>Legacy projects without autolinking</summary>

Use the linking command supported by your older React Native CLI, or follow the manual steps below. Use only one method.

**Android**

1. Include the library in `android/settings.gradle`.

```groovy
include ':react-native-splash-screen'
project(':react-native-splash-screen').projectDir = new File(rootProject.projectDir, '../node_modules/react-native-splash-screen/android')
```

2. Add this line inside `dependencies` in `android/app/build.gradle`.

```groovy
implementation project(':react-native-splash-screen')
```

3. In `MainApplication.java`, add the import and include `new SplashScreenReactPackage()` in the existing list returned by `getPackages()`. Keep the other packages and host methods.

```java
import org.devio.rn.splashscreen.SplashScreenReactPackage;
```

**iOS**

If your existing Podfile provides `React-Core`, add this line inside the app target in `ios/Podfile` and run `pod install` from `ios/`.

```ruby
pod 'react-native-splash-screen', :path => '../node_modules/react-native-splash-screen'
```

For manual Xcode linking without CocoaPods, add `node_modules/react-native-splash-screen/ios/SplashScreen.xcodeproj` to the project, then link `libSplashScreen.a` under **Build Phases → Link Binary With Libraries**. If Xcode cannot find `RNSplashScreen.h`, add `$(SRCROOT)/../node_modules/react-native-splash-screen/ios` to the app target’s **Header Search Paths**. These paths assume the Xcode project is in `ios/`.

</details>

Choose [Android](#android-launch-layout) or [iOS](#ios), then continue with [JS](#usage).

### Android launch layout

Copy `node_modules/react-native-splash-screen/examples/launch_screen.xml` to `android/app/src/main/res/layout/launch_screen.xml`. Create the `layout` directory if necessary. Keep your existing design if the destination already exists.

If your package lacks the file, create it at the destination with this XML. It works without any image files.

```xml
<TextView xmlns:android="http://schemas.android.com/apk/res/android"
    android:layout_width="match_parent"
    android:layout_height="match_parent"
    android:background="#14394C"
    android:gravity="center"
    android:text="Hello"
    android:textColor="#F2F9F9"
    android:textSize="32sp"
    android:textStyle="bold" />
```

### Android activity

In `android/app/src/main/java/`, search for `MainActivity.kt` or `MainActivity.java` under your app’s package. Keep the existing class, React delegate and package declaration. Use only the language that matches the file.

**Kotlin** · Put the imports with the other imports. Skip any you already have.

```kotlin
import android.os.Bundle
import org.devio.rn.splashscreen.SplashScreen
```

Inside `class MainActivity`, add this method **only if it is missing**. If you already have `onCreate`, insert only `SplashScreen.show(this)` immediately before `super.onCreate(...)`. Keep the original argument, including `null` if present.

```kotlin
override fun onCreate(savedInstanceState: Bundle?) {
    SplashScreen.show(this)
    super.onCreate(savedInstanceState)
}
```

<details>
<summary>Java · MainActivity.java</summary>

Add missing imports at the top of the file.

```java
import android.os.Bundle;
import org.devio.rn.splashscreen.SplashScreen;
```

If `onCreate` exists, insert only `SplashScreen.show(this);` before the existing superclass call. Otherwise add this method inside `MainActivity`.

```java
@Override
protected void onCreate(Bundle savedInstanceState) {
    SplashScreen.show(this);
    super.onCreate(savedInstanceState);
}
```

</details>

Next, [hide the splash from JS](#usage).

### iOS

Open your app in Xcode. If CocoaPods has already generated a workspace, open the `.xcworkspace`. The example assumes one window.

**Already have LaunchScreen.storyboard?** If the installed `RNSplashScreen.h` includes `allowRedisplay:`, keep your static launch storyboard. Check its app target membership and select **Is Initial View Controller** on its entry scene. No matching Storyboard ID is required. Continue with Swift or Objective-C below.

**Using an XIB (including 3.3.4 and earlier)**

1. Copy `node_modules/react-native-splash-screen/examples/LaunchScreen.xib` into your app’s iOS source folder, next to the delegate. Keep an existing custom XIB if it already has one top-level view. On older packages, use **Download raw file** on the [LaunchScreen.xib example](https://github.com/crazycodeboy/react-native-splash-screen/blob/v3.3.3/examples/LaunchScreen.xib).
2. Add it to the app target in Xcode. Verify **Target Membership** and one entry under **Build Phases → Copy Bundle Resources**. Set **Launch Screen File** to `LaunchScreen`.
3. When switching to the XIB, remove the same-named storyboard from the app target. If both resources exist, the library prefers the XIB.

#### Swift setup

1. In the app target, find **Build Settings → Objective-C Bridging Header**. Use the existing header. If it is blank, create `Bridging-Header.h` beside the Swift delegate. For an app named HelloWorld, the setting would be `HelloWorld/Bridging-Header.h`. Add this line to the header.

```objc
#import "RNSplashScreen.h"
```

2. Search the Swift files for `startReactNative(`. RN 0.89.0 uses `SceneDelegate.swift`. RN 0.81.0 and 0.84.0 use `AppDelegate.swift`. Insert this block immediately **after the closing parenthesis** of that call, before the method returns.

```swift
if let window = window {
    RNSplashScreen.showSplash("LaunchScreen", inRootView: window)
}
```

Continue with [JS](#usage). Skip the next section if you use Swift.

#### Objective-C and Objective-C++ setup

For RCTAppDelegate projects, import `RNSplashScreen.h` in AppDelegate.mm. Keep the module name and initial props. Replace the line that returns the superclass result with this code, using the launch resource you selected above.

```objc
BOOL ready = [super application:application didFinishLaunchingWithOptions:launchOptions];
if (ready && self.window) {
    [RNSplashScreen showSplash:@"LaunchScreen" inRootView:self.window];
}
return ready;
```

If your app creates its own root view, pass it to `showSplash:inRootView:` after creating it. This path returns immediately. Call `hide()` when the first screen or an error screen is ready. Do not also call `[RNSplashScreen show]`.

Legacy `show` waits inside the launch delegate. In 3.3.2 this can continue indefinitely if JS never hides the splash. In 3.3.3 the loop checks a two-second deadline, so a slow app may show its background earlier. An overlay added with `showSplash` stays until you call `hide()` or JS fails to load.

## Usage

For a quick check in a fresh project, use the following as the contents of the root `App.tsx` or `App.js` imported by `index.js`. Use the file you already have. In an existing app, keep your UI and add the import and effect to the first usable screen.

```javascript
import React, {useEffect, useState} from 'react';
import {Button, View} from 'react-native';
import SplashScreen from 'react-native-splash-screen';

export default function App() {
  const [taps, setTaps] = useState(0);
  useEffect(() => {
    SplashScreen.hide();
  }, []);

  return (
    <View style={{flex: 1, justifyContent: 'center'}}>
      <Button title={`Taps ${taps}`} onPress={() => setTaps(n => n + 1)} />
    </View>
  );
}
```

Show once in native code. If startup depends on a request, let the error or retry screen call `hide()` too. Otherwise a network failure can leave the overlay up.

## Run and check

From your app root, run `npm start` in one terminal. In a second terminal in the same directory, follow the row for your platform. Use your project’s own scripts if they have different names.

| Platform | In the second terminal |
| --- | --- |
| Android | Run `adb devices`. With one device marked `device`, run `npm run android`. |
| iOS on macOS | Run `cd ios`, `pod install`, `cd ..`, then `npm run ios`. If your team uses Bundler, install the gems with `bundle install` and use `bundle exec pod install`. |

Fully close the app, then open it from its icon. With the sample above, tap the button and watch **0** change to **1**. Return from the background and tap again. For a network-dependent app, also try launching offline and check that the retry screen is usable.

## Troubleshooting

| Symptom | First check |
| --- | --- |
| `SplashScreen` is null or undefined | Run `npx react-native config` in your app root. Look for `react-native-splash-screen` under dependencies. Install Pods on iOS and rebuild the native app. |
| The launch image stays up | Confirm the component with `hide()` actually mounts. Try the [minimal screen](#usage) before adding your startup requests back. |
| Android reports a missing layout or drawable | Use the [text-only layout](#android-launch-layout) first. Check the exact file name and directory. |
| iOS cannot find `RNSplashScreen.h` or the XIB | Check the Pods workspace, [bridging header](#swift-setup), target membership and the case of `LaunchScreen`. |

If you see two **successive** splash screens on Android 12+, check the [system splash screen and launch theme](https://developer.android.com/develop/ui/views/launch/splash-screen/migrate). A second call to `hide()` cannot change the system launch screen.

[Diagnose a stuck launch](https://github.com/crazycodeboy/react-native-splash-screen/blob/master/docs/launch-checks.md) · [Why a rendered Android screen ignored taps](https://github.com/crazycodeboy/react-native-splash-screen/blob/master/docs/android-startup.md)

### Android build fails after a React Native upgrade

| First error in the build log | What to check |
| --- | --- |
| `Duplicate class android.support.v4…` in `support-compat` and `androidx.core` | Run the command below to find which dependency pulls in the old Support Library. |
| `Namespace not specified` for `:react-native-splash-screen` | Check the library's `android/build.gradle`. [AGP 8](https://developer.android.com/build/releases/agp-8-0-0-release-notes#namespace-dsl) needs the module namespace `org.devio.rn.splashscreen`. Keep your app's own namespace. |
| `proguard-android.txt` is no longer supported | If this library is the failing module, upgrade to 3.3.2 or later and rebuild. If another module fails, check its default file. See [AGP 9 changes](https://developer.android.com/build/releases/agp-9-0-0-release-notes). |

Run this from the app's `android/` directory. On Windows, use `.\gradlew.bat` in place of `./gradlew`.

```sh
./gradlew :app:dependencyInsight --configuration releaseRuntimeClasspath --dependency support-compat
```

With 3.3.0, the dependency path can run through `react-native-splash-screen → appcompat-v7 → support-compat`. Version 3.3.1 selects AndroidX AppCompat when `android.useAndroidX=true` and retains the Support Library for legacy hosts. If other libraries still pull in `support-compat`, inspect those paths too. See [#652](https://github.com/crazycodeboy/react-native-splash-screen/issues/652) and [#672](https://github.com/crazycodeboy/react-native-splash-screen/issues/672).

## Upgrade

### 3.5.0 · TurboModules and the legacy bridge

**Upgrading from 3.4.0?** Keep your launch layout, native entry point and existing `show()` and `hide()` calls. The library now supplies a Codegen spec for the New Architecture. You can upgrade the library without switching your app’s architecture.

1. Save your current dependency and lock files. From the app root, run `npm install --save-exact react-native-splash-screen@3.5.0` or pin the same version with your package manager.
2. **Android** · Use your app’s existing React Native Gradle setup. Keep one package registration. If you use autolinking, remove any duplicate manual entry. On RN 0.81 the library follows `newArchEnabled`. [RN 0.82 and later](https://reactnative.dev/blog/2025/10/08/react-native-0.82) use the New Architecture even without that flag. Let Gradle generate the spec during the build.
3. **iOS** · In `ios/`, run `pod install` (or `bundle exec pod install` with Bundler). Confirm the new version in `Podfile.lock`. Open the workspace. For legacy manual linking, keep the bundled Xcode project. If your project lists `RNSplashScreen.m` directly, replace that reference with `RNSplashScreen.mm`. Keep the same header. Use CocoaPods for Codegen.
4. Rebuild the native app on both platforms. [Check cold start and taps after resume](#run-and-check). For iOS redisplay, check that one hide clears two shows. A JS-only update cannot install a native module.

**Troubleshooting** · If `NativeSplashScreenSpec` or the generated iOS header is missing, check that `node_modules/react-native-splash-screen/src/specs/NativeSplashScreen.ts` is installed. Check the dependency in `npx react-native config`, then rerun the native build or Pod installation. If you use a custom Gradle layout, check that the app and the library resolve the same React Native installation.

**Rollback** · Restore your previous manifest, lock files and any manual source references together. Run your locked install (for npm, `npm ci`), reinstall Pods if applicable, then rebuild the native app. For a 3.4.0 baseline you can also pin `react-native-splash-screen@3.4.0`.

### 3.4.0 · iOS launch resources

Keep an existing static storyboard with its initial controller, or use an XIB. The XIB wins when both names match. [Redisplay](#optional-ios-redisplay) is opt-in.

### 3.3.4 · Starter layouts in the npm package

The Android XML and iOS XIB are available after installation. Existing apps can keep their own layouts and the same `show` and `hide` calls. The [example checks](https://github.com/crazycodeboy/react-native-splash-screen/pull/691/checks) exercise the packaged files on RN 0.81.0 and 0.89.0.

### 3.3.3 · Android window cleanup and iOS startup

**Android** now dismisses the splash dialog when its Activity is destroyed, even if JS never called `hide()`. If Android rejects the window token, startup continues without that dialog.

**iOS** now stops waiting after about two seconds in the legacy `[RNSplashScreen show]` call if JS never calls `hide()`. Slow launches may reveal the app background earlier. To keep an overlay until the first screen is ready, use [the XIB setup](#swift-setup) and call `hide()` from JS.

When upgrading, remove only patches covered by this release. If you use CocoaPods, run `pod install` in `ios/`. Rebuild the native app.

## Compatibility

The [3.5.0 checks](https://github.com/crazycodeboy/react-native-splash-screen/pull/697/checks) use Release builds on simulators and emulators. These are the configurations covered by CI. Older React Native versions in the peer range need separate app testing.

| React Native | Android | iOS |
| --- | --- | --- |
| 0.89.0 | TurboModule | TurboModule · SceneDelegate |
| 0.84.0 | Upgrade from 3.4.0 without the architecture flag | Upgrade Pods from 3.4.0 · AppDelegate |
| 0.81.0 | Legacy and TurboModule | Legacy and TurboModule · AppDelegate |
| 0.75.4 | Legacy | Untested |

## Android customization

### Custom artwork

To use artwork, put `launch_screen.png` in `android/app/src/main/res/drawable/` and replace the layout above with the following XML. `centerCrop` preserves the aspect ratio and may crop the edges. Use `fitCenter` to keep the whole image visible.

```xml
<ImageView xmlns:android="http://schemas.android.com/apk/res/android"
    android:layout_width="match_parent"
    android:layout_height="match_parent"
    android:src="@drawable/launch_screen"
    android:scaleType="centerCrop" />
```

**A white flash or an Android 8.0 startup crash**

Match the window background to the launch layout and first screen. On Android 8.0, a translucent Activity with a fixed orientation can [crash at launch](https://github.com/crazycodeboy/react-native-splash-screen/issues/224). If the theme sets `android:windowIsTranslucent`, remove it and cold-start on the affected device. For landscape, keep the default layout and provide a second `res/layout-land/launch_screen.xml`.

**Optional custom theme**

To customize the dialog, add this style inside `<resources>` in `android/app/src/main/res/values/styles.xml`. Set the visible background in your launch layout. On Android 15, [apps targeting API 35](https://developer.android.com/about/versions/15/behavior-changes-15) draw behind the status bar. A theme color alone cannot set its background.

```xml
<style name="SplashScreenTheme" parent="SplashScreen_SplashTheme">
    <item name="android:colorBackground">#14394C</item>
</style>
```

Use this call in place of the default `show(this)` in `MainActivity`.

```java
SplashScreen.show(this, R.style.SplashScreenTheme, false);
```

## API

| Call | Where to use it |
| --- | --- |
| `SplashScreen.show(this)` | Android, once in the launch Activity |
| `SplashScreen.show(this, true)` | Android, use the fullscreen theme |
| `SplashScreen.show(this, R.style.SplashScreenTheme, false)` | Android 3.3.x, use a [custom theme](#android-customization) without requesting fullscreen |
| `SplashScreen.hide()` | JavaScript, once the first screen or a fallback is ready |

### Optional iOS redisplay

The default setup is for launch only. To show the overlay again from JS, check that your installed header includes `allowRedisplay:` (unavailable in 3.3.4 and earlier). Replace the native presentation call above with the matching line below, install Pods and rebuild.

```swift
RNSplashScreen.showSplash("LaunchScreen", inRootView: window, allowRedisplay: true)
```

```objc
[RNSplashScreen showSplash:@"LaunchScreen" inRootView:self.window allowRedisplay:YES];
```

Keep the initial `SplashScreen.hide()` when the first screen is ready. Later, call `SplashScreen.show()` in the foreground and pair it with `SplashScreen.hide()` in a `finally` block. One hide clears repeated shows.

Only one host is active at a time. After switching windows, call the native method on the new host. Redisplay is ignored on hidden or detached hosts and outside the active key window. Pass the resource name without its extension. If the resource is missing, launch continues without an overlay.

## Testing

### Android dialog regression tests

From a source checkout, run `gradle -p tests/android test` with JDK 17 and Gradle 8.14.3. The tests run the library's Java code against Robolectric on API 28 and 35, using framework resources. They cover repeated calls, queued calls and Activity changes. They do not exercise a React Native build, the app's resources or the system launch screen.

### Android release test

The [workflow](https://github.com/crazycodeboy/react-native-splash-screen/actions/workflows/android-release.yml) builds a React Native 0.75.4 release APK with Hermes and the legacy architecture. On an API 35 x86_64 emulator, the [test app](https://github.com/crazycodeboy/react-native-splash-screen/tree/master/tests/android-release) deliberately calls `show()` in Kotlin and JavaScript. The test waits for the splash, signals JS to hide it once, taps the home screen, resumes the app and repeats the check after Activity recreation. For normal app code, keep only the native `show()`.

Test your own theme, device and architecture before shipping. See [compatibility](#compatibility) for the other configurations.

### Jest

For a Jest project that uses React Native’s Babel preset, put this manual mock in `__mocks__/react-native-splash-screen.js` and call `jest.mock('react-native-splash-screen')` in the test.

```javascript
export default {show: jest.fn(), hide: jest.fn()};
```

<a name="try-the-demo"></a>

## Examples

This standalone app already has the Kotlin and Swift setup. To add the library to your own app, use [Quick start](#quick-start).

Use Git, Node 24, npm and tar. Set up [the native tools](https://reactnative.dev/docs/set-up-your-environment) for one platform. For Android, start an emulator in Android Studio with JDK 17, SDK Platform 37 and Build-Tools 37.0.0 installed. For iOS, use macOS with Xcode 26, an iPhone simulator and CocoaPods.

**Terminal 1** · From an empty folder, run each line in order. If a step fails, stop there and check the [demo guide](https://github.com/crazycodeboy/react-native-splash-screen/tree/master/examples#if-you-get-stuck). Leave Metro, the JavaScript server, running after the last command.

```sh
git clone --depth 1 https://github.com/crazycodeboy/react-native-splash-screen.git rnss-guide
cd rnss-guide
node examples/create.mjs ../SplashDemo
cd ../SplashDemo
npm install --ignore-scripts
npm start
```

**Terminal 2** · Open the new `SplashDemo` folder next to `rnss-guide`. Run **one** of these options.

**Android**

```sh
npm run android
```

**iOS · macOS**

```sh
cd ios
pod install
cd ..
npm run ios
```

Look for **Welcome home**. Tap **Taps 0** and expect **Taps 1**. Go to the home screen, reopen the app and tap again. The initial **Hello** can disappear quickly. The demo is already configured. See the [demo guide](https://github.com/crazycodeboy/react-native-splash-screen/tree/master/examples) for SDK versions, setup errors and the files to compare.

## Contribution

When reporting a stuck splash screen, include your React Native and library versions, device OS, and where you call `show` and `hide`. A minimal reproduction or a short release-build recording helps distinguish a retained dialog from the Android system splash screen.

Pull requests are welcome. If you want to change the API or do something big it is best to create an issue and discuss it first.

---

[Original launch screen tutorial (Chinese)](https://github.com/crazycodeboy/RNStudyNotes/blob/master/React%20Native%20%E9%97%AE%E9%A2%98%E5%8F%8A%E8%A7%A3%E5%86%B3%E6%96%B9%E6%A1%88%E5%90%88%E9%9B%86/React%20Native%20%E5%90%AF%E5%8A%A8%E7%99%BD%E5%B1%8F%E9%97%AE%E9%A2%98%E8%A7%A3%E5%86%B3%E6%95%99%E7%A8%8B/React%20Native%20%E5%90%AF%E5%8A%A8%E7%99%BD%E5%B1%8F%E9%97%AE%E9%A2%98%E8%A7%A3%E5%86%B3%E6%95%99%E7%A8%8B.md) · [Flutter splash screen](https://github.com/crazycodeboy/flutter_splash_screen) · [MIT License](https://github.com/crazycodeboy/react-native-splash-screen/blob/master/LICENSE)
