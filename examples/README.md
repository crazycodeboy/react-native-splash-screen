# A first screen you can tap

[中文](#中文) · [Android layout](launch_screen.xml) · [iOS view](LaunchScreen.xib) · [React screen](App.js)

Generate an app from a checksum-verified React Native Community template. Use a sibling directory to keep the checkout out of Metro’s search path.

| React Native | Library source | Purpose |
| --- | --- | --- |
| 0.89.0 (default) | Local `npm pack` archive of this checkout | Exercise the AGP 9 fix included in 3.3.2. |
| 0.81.0 | Published 3.3.2 from npm | Compare the latest stable package against the checkout on the newer template. |

[AGP 9 dropped support for the old default ProGuard file](https://developer.android.com/build/releases/agp-9-0-0-release-notes). The [0.89.0 build with the published 3.3.1 package](https://github.com/crazycodeboy/react-native-splash-screen/actions/runs/49009090480/job/150743615663) fails during library configuration. This checkout selects `proguard-android-optimize.txt` and keeps library minification off.

From the repository root, use Node 24, npm, tar and the [native build tools for your platform](https://reactnative.dev/docs/set-up-your-environment).

```sh
node examples/create.mjs ../SplashDemo
cd ../SplashDemo
npm install --ignore-scripts
```

Start Metro with `npm start`. In another terminal in the generated directory, use `npm run android` with a booted emulator. For iOS on macOS, run `cd ios && pod install && cd ..` first, then `npm run ios`.

1. Cold-start the app. Look for **Hello** followed by **Welcome home**.
2. Tap **Taps 0** and check that it reads **Taps 1**. Background and resume the app, then tap again.
3. To compare with the version in [#674](https://github.com/crazycodeboy/react-native-splash-screen/issues/674), generate a separate control with `node examples/create.mjs ../SplashControl 0.81.0` from the checkout. This older version is for reproducing upgrade issues. Use Xcode 16.4 for the 0.81.0 control. Its `fmt` dependency [fails to compile on Xcode 26](https://github.com/crazycodeboy/react-native-splash-screen/actions/runs/49009703111/job/150745614616).

## Native entry points

Android adds the following to the template’s `MainActivity.kt`, keeping its React delegate. Include `android.os.Bundle` and `org.devio.rn.splashscreen.SplashScreen`. The layout belongs in `android/app/src/main/res/layout/launch_screen.xml`.

```kt
override fun onCreate(savedInstanceState: Bundle?) {
  SplashScreen.show(this)
  super.onCreate(savedInstanceState)
}
```

On iOS, the template starts React Native in **AppDelegate.swift** on 0.81.0 and **SceneDelegate.swift** on 0.89.0. In the app’s Objective-C bridging header, add `#import "RNSplashScreen.h"`. Use an XIB named `LaunchScreen` with one top-level view, include it in the target’s resources and select it as the launch screen. The generator replaces the template storyboard. A storyboard with the same base name cannot be loaded by `showSplash`.

Place this immediately after `startReactNative(...)` in the delegate that owns the window.

```swift
if let window = window {
  RNSplashScreen.showSplash("LaunchScreen", inRootView: window)
}
```

This attaches a temporary view and lets the delegate return. Avoid adding a second `RNSplashScreen.show()` that waits for JavaScript. The example uses one window. Test multi-scene apps separately.

In [App.js](App.js), the first usable screen calls `SplashScreen.hide()` after mounting. If your app needs asynchronous startup work, make sure the error screen can dismiss the overlay too.

## What CI exercises

The [example checks](../.github/workflows/modern-examples.yml) use disposable apps with the two library sources above. Android swaps in the [regression fixture](../tests/android-release) to force a second show, hide once, tap a button and recreate the Activity. iOS instruments the Swift call, launches a release build in a simulator and checks that the added view leaves the window. Both require Fabric. These checks have different coverage from the [legacy Android checkout test](../.github/workflows/android-release.yml).

## 中文

从仓库根目录执行上方命令，在新目录下生成应用。默认使用 RN 0.89.0 和当前源码打出的 npm 压缩包。线上 3.3.1 使用的旧版 ProGuard 配置在 AGP 9 上会报错。对照旧项目时可指定 RN 0.81.0，它会安装 npm 正式版 3.3.2。生成器会拒绝覆盖已有目录。

- Android 在 `MainActivity.kt` 中显示启动屏，保留模板原有的 React 代理。
- iOS 的 RN 0.81.0 模板在 `AppDelegate.swift` 中启动，0.89.0 模板在 `SceneDelegate.swift` 中启动。在创建窗口的代理中调用上方 Swift 代码，使用已加入应用资源的单根视图 XIB。这样启动回调可以直接返回。不要再叠加调用会等待 JS 的 `show()`。
- JS 在首页挂载后调用一次 `hide()`。冷启动后点击按钮，确认计数从 0 变成 1，切到后台再返回，重新点击。

The [original RN 0.62.3 example](https://github.com/crazycodeboy/react-native-splash-screen/tree/v3.3.1/examples) is preserved for reference.
