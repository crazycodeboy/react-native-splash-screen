# react-native-splash-screen

[![npm](https://img.shields.io/npm/v/react-native-splash-screen.svg)](https://www.npmjs.com/package/react-native-splash-screen)
[![MIT](https://img.shields.io/badge/license-MIT-blue.svg)](https://github.com/crazycodeboy/react-native-splash-screen/blob/master/LICENSE)

Keep the launch screen visible on Android and iOS until your React Native app has a screen to show.

[中文说明](https://github.com/crazycodeboy/react-native-splash-screen/blob/master/README.zh.md) · [Releases](https://github.com/crazycodeboy/react-native-splash-screen/releases) · [Compatibility](#compatibility) · [iOS Swift](#swift-setup) · [Android build errors](#android-build-fails-after-a-react-native-upgrade) · [Installation](#installation) · [Usage](#usage) · [Testing](#testing) · [Troubleshooting](#troubleshooting)

## Android splash screen stuck after hide()?

**[3.3.2](https://github.com/crazycodeboy/react-native-splash-screen/releases/tag/v3.3.2) fixes the AGP 9 build failure caused by the old default ProGuard file.** If you hit this error on 3.3.1 while upgrading to RN 0.89, update the package and rebuild.

This release includes the [3.3.1 fixes](https://github.com/crazycodeboy/react-native-splash-screen/releases/tag/v3.3.1). One `hide()` clears repeated calls to `show()` on the same Activity. AndroidX apps avoid the legacy Support Library dependency through this package, and the library declares its AGP 8 namespace.

```sh
npm install react-native-splash-screen@3.3.2
```

1. If you use `patch-package`, remove only the changes covered by this release. Rebuild the native Android app.
2. Cold-start a release build and tap a button on the first screen. Send the app to the background, return and tap again.
3. Staying on 3.3.0? Keep one `SplashScreen.show(this)` before `super.onCreate(...)` in `MainActivity.onCreate`. Remove the extra JS `show()`. Call `SplashScreen.hide()` once the first screen or a fallback is ready.

[Case study · Why a rendered screen ignored taps](https://github.com/crazycodeboy/react-native-splash-screen/blob/master/docs/android-startup.md)

If you see two **successive** splash screens on Android 12+, check the [system splash screen and launch theme](https://developer.android.com/develop/ui/views/launch/splash-screen/migrate). A second call to `hide()` cannot change the system launch screen.

If this helped, [star the repository](https://github.com/crazycodeboy/react-native-splash-screen) to find it again and [follow @crazycodeboy](https://github.com/crazycodeboy) for React Native maintenance notes.

## Compatibility

These are release-build observations for specific configurations. The Android checks exercise touch input. The iOS check verifies that a temporary view is attached and removed.

| Environment | Library source | Result |
| --- | --- | --- |
| RN 0.75.4 · Android 15 legacy | Checkout archive | [Cold launch, tap, resume and Activity recreation passed](#android-release-test) |
| RN 0.81.0 · Android 15 Fabric | npm 3.3.1 | [A tap reached the app after two shows and one hide](https://github.com/crazycodeboy/react-native-splash-screen/actions/runs/49009090480/job/150743615695) |
| RN 0.81.0 · iOS 18.5 Fabric | npm 3.3.1 | [Swift AppDelegate attached the view and JS removed it](https://github.com/crazycodeboy/react-native-splash-screen/actions/runs/49010093534/job/150746895101) |
| RN 0.89.0 · iOS 26.4.1 Fabric | npm 3.3.1 | [Swift SceneDelegate attached the view and JS removed it](https://github.com/crazycodeboy/react-native-splash-screen/actions/runs/49009090480/job/150743615682) |
| RN 0.89.0 · Android AGP 9.2.1 | npm 3.3.1 | [Build fails on the old default ProGuard file](https://github.com/crazycodeboy/react-native-splash-screen/actions/runs/49009090480/job/150743615663). See [#682](https://github.com/crazycodeboy/react-native-splash-screen/pull/682). |
| RN 0.89.0 · Android 15 Fabric | [#682](https://github.com/crazycodeboy/react-native-splash-screen/pull/682) checkout archive | [Build, tap, resume and recreation passed](https://github.com/crazycodeboy/react-native-splash-screen/actions/runs/49009703111/job/150745614932) |

### Android build fails after a React Native upgrade

| First error in the build log | What to check |
| --- | --- |
| `Duplicate class android.support.v4…` in `support-compat` and `androidx.core` | Run the command below to find which dependency pulls in the old Support Library. |
| `Namespace not specified` for `:react-native-splash-screen` | Check the library's `android/build.gradle`. [AGP 8](https://developer.android.com/build/releases/agp-8-0-0-release-notes#namespace-dsl) needs the module namespace `org.devio.rn.splashscreen`. Keep your app's own namespace. |
| `proguard-android.txt` is no longer supported | If this library is the failing module, upgrade to 3.3.2 and rebuild. If another module fails, check its default file. See [AGP 9 changes](https://developer.android.com/build/releases/agp-9-0-0-release-notes). |

Run this from the app's `android/` directory. On Windows, use `.\gradlew.bat` in place of `./gradlew`.

```sh
./gradlew :app:dependencyInsight --configuration releaseRuntimeClasspath --dependency support-compat
```

With 3.3.0, the dependency path can run through `react-native-splash-screen → appcompat-v7 → support-compat`. Version 3.3.1 selects AndroidX AppCompat when `android.useAndroidX=true` and retains the Support Library for legacy hosts. If other libraries still pull in `support-compat`, inspect those paths too. See [#652](https://github.com/crazycodeboy/react-native-splash-screen/issues/652) and [#672](https://github.com/crazycodeboy/react-native-splash-screen/issues/672).

## Examples  
* [Examples](https://github.com/crazycodeboy/react-native-splash-screen/tree/master/examples)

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

**Android:**

1. In your `android/settings.gradle` file, make the following additions:
```java
include ':react-native-splash-screen'   
project(':react-native-splash-screen').projectDir = new File(rootProject.projectDir, '../node_modules/react-native-splash-screen/android')
```

2. In your android/app/build.gradle file, add the `:react-native-splash-screen` project as a compile-time dependency:

```java
...
dependencies {
    ...
    implementation project(':react-native-splash-screen')
}
```

3. Update the MainApplication.java file to use `react-native-splash-screen` via the following changes:   

```java
import org.devio.rn.splashscreen.SplashScreenReactPackage;

public class MainApplication extends Application implements ReactApplication {

    private final ReactNativeHost mReactNativeHost = new ReactNativeHost(this) {
        @Override
        public boolean getUseDeveloperSupport() {
            return BuildConfig.DEBUG;
        }

        @Override
        protected List<ReactPackage> getPackages() {
            return Arrays.<ReactPackage>asList(
                    new MainReactPackage(),
            new SplashScreenReactPackage()  //here
            );
        }
    };

    @Override
    public ReactNativeHost getReactNativeHost() {
        return mReactNativeHost;
    }
}
```

**iOS:**

1. `cd ios`
2. `pod install`

>OR

1. In XCode, in the project navigator, right click `Libraries` ➜ `Add Files to [your project's name]`
2. Go to `node_modules` ➜ `react-native-splash-screen` and add `SplashScreen.xcodeproj`
3. In XCode, in the project navigator, select your project. Add `libSplashScreen.a` to your project's `Build Phases` ➜ `Link Binary With Libraries`
4. To fix `'RNSplashScreen.h' file not found`, you have to select your project → Build Settings → Search Paths → Header Search Paths to add:

   `$(SRCROOT)/../node_modules/react-native-splash-screen/ios`



</details>

### Native setup

**Android:**

In `MainActivity.kt`, keep the template’s React delegate. Add these imports and place the splash call before the existing `super.onCreate(...)` in `onCreate`.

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
import android.os.Bundle; // here
import com.facebook.react.ReactActivity;
import org.devio.rn.splashscreen.SplashScreen; // here

public class MainActivity extends ReactActivity {
   @Override
    protected void onCreate(Bundle savedInstanceState) {
        SplashScreen.show(this);  // here
        super.onCreate(savedInstanceState);
    }
    // ...other code
}
```

#### Swift setup

1. Add `#import "RNSplashScreen.h"` to the app’s Objective-C bridging header. Check the Objective-C Bridging Header path in Xcode’s build settings.
2. Add a [single-view LaunchScreen.xib](https://github.com/crazycodeboy/react-native-splash-screen/blob/2922693a5dd717152fc8c4cd966279e0be798551/examples/LaunchScreen.xib) to the app target and Copy Bundle Resources. This example replaces the template’s storyboard. The method below loads a XIB by name.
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

Legacy `show` waits inside the launch delegate. In 3.3.2 this can continue indefinitely if JS never hides the splash. This branch limits that wait to roughly two seconds, so a slow app may show its background earlier. The XIB overlay has no such time limit.

## Getting started  

Import `react-native-splash-screen` in your JS file.

`import SplashScreen from 'react-native-splash-screen'`    

### Android:

Create a file called `launch_screen.xml` in `app/src/main/res/layout` (create the `layout`-folder if it doesn't exist). The contents of the file should be the following:

```xml
<?xml version="1.0" encoding="utf-8"?>
<RelativeLayout xmlns:android="http://schemas.android.com/apk/res/android"
    android:orientation="vertical" android:layout_width="match_parent"
    android:layout_height="match_parent">
    <ImageView android:layout_width="match_parent" android:layout_height="match_parent" android:src="@drawable/launch_screen" android:scaleType="centerCrop" />
</RelativeLayout>
```

Customize your launch screen by creating a `launch_screen.png`-file and placing it in an appropriate `drawable`-folder. Android automatically scales drawable, so you do not necessarily need to provide images for all phone densities.
You can create splash screens in the following folders:
* `drawable-ldpi`
* `drawable-mdpi`
* `drawable-hdpi`
* `drawable-xhdpi`
* `drawable-xxhdpi`
* `drawable-xxxhdpi`

Add a color called `primary_dark` in `app/src/main/res/values/colors.xml`

```
<?xml version="1.0" encoding="utf-8"?>
<resources>
    <color name="primary_dark">#000000</color>
</resources>
```


**Optional steps：**

If you want the splash screen to be transparent, follow these steps.

Open `android/app/src/main/res/values/styles.xml` and add `<item name="android:windowIsTranslucent">true</item>` to the file. It should look like this:

```xml
<resources>
    <!-- Base application theme. -->
    <style name="AppTheme" parent="Theme.AppCompat.Light.NoActionBar">
        <!-- Customize your theme here. -->
        <!--设置透明背景-->
        <item name="android:windowIsTranslucent">true</item>
    </style>
</resources>
```

**To learn more see [examples](https://github.com/crazycodeboy/react-native-splash-screen/tree/master/examples)**


If you want to customize the color of the status bar when the splash screen is displayed:

Create `android/app/src/main/res/values/colors.xml` and add
```xml
<?xml version="1.0" encoding="utf-8"?>
<resources>
    <color name="status_bar_color">#000000</color>
</resources>
```

Create a style definition for this in `android/app/src/main/res/values/styles.xml`:
```xml
<?xml version="1.0" encoding="utf-8"?>
<resources>
    <style name="SplashScreenTheme" parent="SplashScreen_SplashTheme">
        <item name="colorPrimaryDark">@color/status_bar_color</item>
    </style>
</resources>
```

For a custom theme, replace the default call with this three-argument form. Set the last argument to `true` for fullscreen behavior.
```java
SplashScreen.show(this, R.style.SplashScreenTheme, false);
```

### iOS    

The system launch screen can use a storyboard or XIB. The [Swift setup](#swift-setup) uses a XIB to keep the same view visible after system launch.

**Learn more to see [examples](https://github.com/crazycodeboy/react-native-splash-screen/tree/master/examples)**

- [via LaunchScreen.storyboard Tutorial](https://github.com/crazycodeboy/react-native-splash-screen/blob/master/add-LaunchScreen-tutorial-for-ios.md)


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
| `SplashScreen.show(this, R.style.SplashScreenTheme, false)` | Android 3.3.x, custom theme without forcing fullscreen |
| `SplashScreen.hide()` | JavaScript, once the first screen or a fallback is ready |

JavaScript also exposes `show()`. Avoid calling it after native initialization. The iOS launch flow does not provide a general-purpose loading overlay.

## Testing

### Android dialog regression tests

From a source checkout, run `gradle -p tests/android test` with JDK 17 and Gradle 8.14.3. The tests run the library's Java code against Robolectric on API 28 and 35, using framework resources. They cover repeated calls, queued calls and Activity changes. They do not exercise a React Native build, the app's resources or the system launch screen.

### Android release test

The [workflow](https://github.com/crazycodeboy/react-native-splash-screen/actions/workflows/android-release.yml) builds a React Native 0.75.4 release APK with Hermes and the legacy architecture. On an API 35 x86_64 emulator, the [test app](https://github.com/crazycodeboy/react-native-splash-screen/tree/master/tests/android-release) deliberately calls `show()` in Kotlin and JavaScript. The test waits for the splash, signals JS to hide it once, taps the home screen, resumes the app and repeats the check after Activity recreation. For normal app code, keep only the native `show()`.

Test your own theme, device and architecture before shipping. See [compatibility](#compatibility) for the other configurations.

### Jest

For Jest to work you will need to mock this component. Here is an example:

```
// __mocks__/react-native-splash-screen.js
export default {
  show: jest.fn().mockImplementation( () => { console.log('show splash screen'); } ),
  hide: jest.fn().mockImplementation( () => { console.log('hide splash screen'); } ),
}
```

## Troubleshooting 

Start with [launch checks by symptom](https://github.com/crazycodeboy/react-native-splash-screen/blob/master/docs/launch-checks.md) for build failures, stuck overlays, double splash screens or deep links.

### Splash screen always appears stretched/distorted
Add the ImageView with a scaleType in the `launch_screen.xml`, e.g.:
```
<?xml version="1.0" encoding="utf-8"?>
<FrameLayout
  xmlns:android="http://schemas.android.com/apk/res/android"
  android:layout_width="match_parent"
  android:layout_height="match_parent"
  android:orientation="vertical"
>
  <ImageView 
    android:src="@drawable/launch_screen"
    android:layout_width="match_parent"
    android:layout_height="match_parent"
    android:scaleType="centerCrop"
  >
  </ImageView>
</FrameLayout>
```

## Contribution

When reporting a stuck splash screen, include your React Native and library versions, device OS, and where you call `show` and `hide`. A minimal reproduction or a short release-build recording helps distinguish a retained dialog from the Android system splash screen.

Pull requests are welcome. If you want to change the API or do something big it is best to create an issue and discuss it first.

---

[Original launch screen tutorial (Chinese)](https://github.com/crazycodeboy/RNStudyNotes/blob/master/React%20Native%20%E9%97%AE%E9%A2%98%E5%8F%8A%E8%A7%A3%E5%86%B3%E6%96%B9%E6%A1%88%E5%90%88%E9%9B%86/React%20Native%20%E5%90%AF%E5%8A%A8%E7%99%BD%E5%B1%8F%E9%97%AE%E9%A2%98%E8%A7%A3%E5%86%B3%E6%95%99%E7%A8%8B/React%20Native%20%E5%90%AF%E5%8A%A8%E7%99%BD%E5%B1%8F%E9%97%AE%E9%A2%98%E8%A7%A3%E5%86%B3%E6%95%99%E7%A8%8B.md) · [Flutter splash screen](https://github.com/crazycodeboy/flutter_splash_screen) · [MIT License](https://github.com/crazycodeboy/react-native-splash-screen/blob/master/LICENSE)
