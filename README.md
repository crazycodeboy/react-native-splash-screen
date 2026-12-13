# react-native-splash-screen

[![npm](https://img.shields.io/npm/v/react-native-splash-screen.svg)](https://www.npmjs.com/package/react-native-splash-screen)
[![MIT](https://img.shields.io/badge/license-MIT-blue.svg)](https://github.com/crazycodeboy/react-native-splash-screen/blob/master/LICENSE)

Keep the launch screen visible on Android and iOS until your React Native app has a screen to show.

[中文说明](https://github.com/crazycodeboy/react-native-splash-screen/blob/master/README.zh.md) · [Releases](https://github.com/crazycodeboy/react-native-splash-screen/releases) · [Compatibility](#compatibility) · [iOS Swift](#swift-setup) · [Android build errors](#android-build-fails-after-a-react-native-upgrade) · [Installation](#installation) · [Usage](#usage) · [Testing](#testing) · [Troubleshooting](#troubleshooting)

## 3.3.3 · Android window cleanup and iOS startup

**Android** now dismisses the splash dialog when its Activity is destroyed, even if JS never called `hide()`. If Android rejects the window token, startup continues without that dialog.

**iOS** now stops waiting after about two seconds in the legacy `[RNSplashScreen show]` call if JS never calls `hide()`. Slow launches may reveal the app background earlier. To keep an overlay until the first screen is ready, use [the XIB setup](#swift-setup) and call `hide()` from JS.

```sh
npm install react-native-splash-screen@3.3.3
```

1. When upgrading, remove only patches covered by this release. If you use CocoaPods, run `pod install` in `ios/`. Rebuild the native app.
2. For a new integration, follow the [native setup](#native-setup) for your platform. On Android, add the [launch layout](#android-launch-layout). On both platforms, [hide the splash from JS](#usage).
3. Cold-start a release build and tap a button on the first screen. Send the app to the background, return and tap again.

[Diagnose a stuck launch](https://github.com/crazycodeboy/react-native-splash-screen/blob/master/docs/launch-checks.md) · [Why a rendered Android screen ignored taps](https://github.com/crazycodeboy/react-native-splash-screen/blob/master/docs/android-startup.md)

If you see two **successive** splash screens on Android 12+, check the [system splash screen and launch theme](https://developer.android.com/develop/ui/views/launch/splash-screen/migrate). A second call to `hide()` cannot change the system launch screen.

If this helped, [star the repository](https://github.com/crazycodeboy/react-native-splash-screen) to find it again and [follow @crazycodeboy](https://github.com/crazycodeboy) for React Native maintenance notes.

## Compatibility

These release builds ran on emulators and simulators. The [3.3.3 release checks](https://github.com/crazycodeboy/react-native-splash-screen/releases/tag/v3.3.3) used the candidate archive on RN 0.75.4 and 0.89.0. RN 0.81.0 used the previous public version as a control.

| Environment | Library source | Result |
| --- | --- | --- |
| RN 0.75.4 · Android 15 legacy | 3.3.3 checkout | [Cold launch, tap, resume and Activity recreation passed](https://github.com/crazycodeboy/react-native-splash-screen/actions/runs/49058586111/job/150904539467) |
| RN 0.89.0 · Android 15 Fabric | 3.3.3 checkout | [Build, tap, resume and recreation passed](https://github.com/crazycodeboy/react-native-splash-screen/actions/runs/49056799119/job/150903072556) |
| RN 0.89.0 · iOS Fabric | 3.3.3 checkout | [Swift overlay removed. A separate launch without JS returned from legacy show in 2.050 s](https://github.com/crazycodeboy/react-native-splash-screen/actions/runs/49056799119/job/150903116098) |
| RN 0.81.0 · Android 15 Fabric | npm 3.3.2 | [A tap reached the app after two shows and one hide](https://github.com/crazycodeboy/react-native-splash-screen/actions/runs/49056799119/job/150903110751) |
| RN 0.81.0 · iOS 18.5 Fabric | npm 3.3.2 | [Swift AppDelegate attached the view and JS removed it](https://github.com/crazycodeboy/react-native-splash-screen/actions/runs/49056799119/job/150903073642) |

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

## Examples

[Run the Kotlin and Swift examples](https://github.com/crazycodeboy/react-native-splash-screen/tree/v3.3.3/examples). The two animations below show version 3.0.0. The current demo displays **Hello** followed by **Welcome home**.

![react-native-splash-screen-Android](https://raw.githubusercontent.com/crazycodeboy/react-native-splash-screen/v3.0.0/examples/Screenshots/react-native-splash-screen-Android.gif)
![react-native-splash-screen-iOS](https://raw.githubusercontent.com/crazycodeboy/react-native-splash-screen/v3.0.0/examples/Screenshots/react-native-splash-screen-iOS.gif)

## Installation

### 1. Install the package

```sh
npm install react-native-splash-screen
```

### 2. Link the native module

For projects with autolinking, let React Native register the package. If your iOS app uses CocoaPods, run `pod install` in `ios/`. Continue with the [native setup](#native-setup). Registering the same package manually as well can cause duplicate module errors.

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

### Native setup

**Android**

Add the [launch layout](#android-launch-layout) to the app. Keep the existing React delegate in `MainActivity.kt`. If you already override `onCreate`, add only `SplashScreen.show(this)` before the existing `super.onCreate(...)` and keep its arguments. Otherwise use this example.

```kotlin
import android.os.Bundle
import org.devio.rn.splashscreen.SplashScreen

// Inside MainActivity
override fun onCreate(savedInstanceState: Bundle?) {
    SplashScreen.show(this)
    super.onCreate(savedInstanceState)
}
```

For `MainActivity.java`, use the Java equivalent.

```java
import android.os.Bundle;
import com.facebook.react.ReactActivity;
import org.devio.rn.splashscreen.SplashScreen;

public class MainActivity extends ReactActivity {
   @Override
    protected void onCreate(Bundle savedInstanceState) {
        SplashScreen.show(this);
        super.onCreate(savedInstanceState);
    }
    // ...other code
}
```

#### Swift setup

1. Add `#import "RNSplashScreen.h"` to the app’s Objective-C bridging header. Check the Objective-C Bridging Header path in Xcode’s build settings.
2. Add a [single-view LaunchScreen.xib](https://github.com/crazycodeboy/react-native-splash-screen/blob/v3.3.3/examples/LaunchScreen.xib) to the app target and **Copy Bundle Resources**. Replace the template’s same-named storyboard and select `LaunchScreen` as the launch screen file. The overlay loads a XIB by name.
3. Locate the delegate that owns the window and calls `startReactNative(...)`. This is `AppDelegate.swift` in the 0.81.0 template and `SceneDelegate.swift` in 0.89.0. Add this after the call and before the delegate returns.

```swift
if let window = window {
    RNSplashScreen.showSplash("LaunchScreen", inRootView: window)
}
```

Let the delegate return. Call `SplashScreen.hide()` once from JS when the first screen or error screen mounts. Use this path on its own. This example covers one window.

#### Objective-C and Objective-C++ setup

For RCTAppDelegate projects, import `RNSplashScreen.h` in AppDelegate.mm. Keep the module name and initial props. Replace the line that returns the superclass result with this code, using the single-view XIB above.

```objc
BOOL ready = [super application:application didFinishLaunchingWithOptions:launchOptions];
if (ready && self.window) {
    [RNSplashScreen showSplash:@"LaunchScreen" inRootView:self.window];
}
return ready;
```

If your app creates its own root view, pass it to `showSplash:inRootView:` after creating it. This path returns immediately. Call `hide()` when the first screen or an error screen is ready. Do not also call `[RNSplashScreen show]`.

Legacy `show` waits inside the launch delegate. In 3.3.2 this can continue indefinitely if JS never hides the splash. In 3.3.3 the loop checks a two-second deadline, so a slow app may show its background earlier. The XIB overlay has no such time limit.

## Getting started

### Android launch layout

Create `android/app/src/main/res/layout/launch_screen.xml` in the app. Create the `layout` directory if necessary. This [sample layout](https://github.com/crazycodeboy/react-native-splash-screen/blob/v3.3.3/examples/launch_screen.xml) works without any image files.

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

### iOS

The system launch screen can use a storyboard or XIB. For the overlay controlled by JS, follow the [Swift setup](#swift-setup) or the [Objective-C setup](#objective-c-and-objective-c-setup). Both examples use a XIB.

## Usage

Mount this as the first usable screen. Tap the button to check that input reaches it. If startup depends on asynchronous work, hide the splash when either the home screen or an error screen is ready.

```javascript
import React, {useEffect, useState} from 'react';
import {Button, View} from 'react-native';
import SplashScreen from 'react-native-splash-screen';

export default function Home() {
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

## API

| Call | Where to use it |
| --- | --- |
| `SplashScreen.show(this)` | Android, once in the launch Activity |
| `SplashScreen.show(this, true)` | Android, use the fullscreen theme |
| `SplashScreen.show(this, R.style.SplashScreenTheme, false)` | Android 3.3.x, use a [custom theme](#android-launch-layout) without requesting fullscreen |
| `SplashScreen.hide()` | JavaScript, once the first screen or a fallback is ready |

JavaScript also exposes `show()`. Avoid calling it after native initialization. The iOS launch flow does not provide a general-purpose loading overlay.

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

## Troubleshooting 

Start with [launch checks by symptom](https://github.com/crazycodeboy/react-native-splash-screen/blob/master/docs/launch-checks.md) for build failures, stuck overlays, double splash screens or deep links.

### Splash screen always appears stretched/distorted

Use an `ImageView` with a suitable `scaleType` in the [Android launch layout](#android-launch-layout). A drawable set as the background of a full-screen container can stretch.

## Contribution

When reporting a stuck splash screen, include your React Native and library versions, device OS, and where you call `show` and `hide`. A minimal reproduction or a short release-build recording helps distinguish a retained dialog from the Android system splash screen.

Pull requests are welcome. If you want to change the API or do something big it is best to create an issue and discuss it first.

---

[Original launch screen tutorial (Chinese)](https://github.com/crazycodeboy/RNStudyNotes/blob/master/React%20Native%20%E9%97%AE%E9%A2%98%E5%8F%8A%E8%A7%A3%E5%86%B3%E6%96%B9%E6%A1%88%E5%90%88%E9%9B%86/React%20Native%20%E5%90%AF%E5%8A%A8%E7%99%BD%E5%B1%8F%E9%97%AE%E9%A2%98%E8%A7%A3%E5%86%B3%E6%95%99%E7%A8%8B/React%20Native%20%E5%90%AF%E5%8A%A8%E7%99%BD%E5%B1%8F%E9%97%AE%E9%A2%98%E8%A7%A3%E5%86%B3%E6%95%99%E7%A8%8B.md) · [Flutter splash screen](https://github.com/crazycodeboy/flutter_splash_screen) · [MIT License](https://github.com/crazycodeboy/react-native-splash-screen/blob/master/LICENSE)
