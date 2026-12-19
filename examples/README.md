# A first screen you can tap

[中文](#中文) · [Android layout](launch_screen.xml) · [iOS view](LaunchScreen.xib) · [React screen](App.js)

This demo generates a complete React Native CLI app from a checksum-verified Community template. If you are adding the library to your own app, go to [installation](../README.md#installation).

## Run the demo

Use Git, Node 24, npm and tar. Follow the [environment guide](https://reactnative.dev/docs/set-up-your-environment) for **one** platform.

- **Android** — Use JDK 17. In Android Studio → SDK Manager install Android SDK Platform 37 and Build-Tools 37.0.0 for the default app. Enable **Show Package Details** to select a specific version. Start an emulator in Device Manager. Run `adb devices` and look for one emulator marked `device`. The build SDK and the emulator can differ. CI runs on Android 15 (API 35).
- **iOS** — Use a Mac with Xcode 26, an installed iPhone simulator runtime and CocoaPods. Run `pod --version` to check the command is available.

**Terminal 1** · Start in an empty directory. If you already have the repository, open its root and skip the first two lines. The generator lives in the repository. Choose a new destination alongside the checkout to keep Metro from scanning both projects.

```sh
git clone --depth 1 https://github.com/crazycodeboy/react-native-splash-screen.git rnss-guide
cd rnss-guide
node examples/create.mjs ../SplashDemo
cd ../SplashDemo
npm install --ignore-scripts
npm start
```

Keep Metro running. **Terminal 2** · Open `SplashDemo` next to `rnss-guide` and follow [the run steps](https://reactnative.dev/docs/getting-started-without-a-framework) for one platform. The first build can take several minutes while it downloads native dependencies.

**Android**

```sh
npm run android
```

**iOS on macOS**

```sh
cd ios
pod install
cd ..
npm run ios
```

1. Launch the app from its icon after fully closing it. **Hello** may be brief. Look for **Welcome home**.
2. Tap **Taps 0**. It should read **Taps 1**.
3. Press Home and reopen the app without killing it. Tap again and look for **Taps 2**.

## If you get stuck

| Symptom | First check |
| --- | --- |
| `Already exists` | Open the existing demo, or choose a new directory name and use it in both terminals. The generator refuses to overwrite files. |
| `Cannot find module ...create.mjs` | Run the generator in the cloned repository, where `examples/create.mjs` exists. Installing the npm package alone does not include it. |
| Cannot connect to Metro or port 8081 is busy | Check that Metro is running from this `SplashDemo`. Stop any previous Metro session you started before restarting it here. |
| Android SDK or device missing | Check `ANDROID_HOME`, SDK Platform 37, and the device state in `adb devices`. |
| iOS cannot find Pods | Run `pod install` in `SplashDemo/ios` and open `HelloWorld.xcworkspace` if using Xcode. |

## Which version is running?

| React Native | Library source | Android SDK Platform / Build-Tools | iOS test environment |
| --- | --- | --- | --- |
| 0.89.0 (default) | Local `npm pack` archive of this checkout | 37 / 37.0.0 | Xcode 26 · SceneDelegate |
| 0.84.0 | Local `npm pack` archive of this checkout | 36 / 36.0.0 | Xcode 26 · AppDelegate |
| 0.81.0 (upgrade comparison) | Local `npm pack` archive of this checkout | 36 / 36.0.0 | Xcode 16.4 · AppDelegate |

Run `npm ls react-native react-native-splash-screen --depth=0` in the generated app. All demos use the same checkout and copy the layouts from its npm archive. To test later changes, generate a fresh app in a new folder. Keep the 0.81.0 template for reproducing older environments. Use the default demo for new projects.

To reproduce older projects like [#674](https://github.com/crazycodeboy/react-native-splash-screen/issues/674), run `node examples/create.mjs ../SplashControl 0.81.0` from the checkout. Continue from `npm install --ignore-scripts` in `SplashControl` using the second row above. On iOS, the older template’s `fmt` dependency [fails to compile on Xcode 26](https://github.com/crazycodeboy/react-native-splash-screen/actions/runs/49009703111/job/150745614616). All versions use `com.helloworld` on Android. Use separate emulators to keep multiple versions installed.

[AGP 9 dropped support for the old default ProGuard file](https://developer.android.com/build/releases/agp-9-0-0-release-notes). The [0.89.0 build with the published 3.3.1 package](https://github.com/crazycodeboy/react-native-splash-screen/actions/runs/49009090480/job/150743615663) fails during library configuration. This checkout selects `proguard-android-optimize.txt` and keeps library minification off.

## Native entry points

Android adds the following to the template’s `MainActivity.kt`, keeping its React delegate. Include `android.os.Bundle` and `org.devio.rn.splashscreen.SplashScreen`. The layout belongs in `android/app/src/main/res/layout/launch_screen.xml`.

```kt
override fun onCreate(savedInstanceState: Bundle?) {
  SplashScreen.show(this)
  super.onCreate(savedInstanceState)
}
```

On iOS, the template starts React Native in **AppDelegate.swift** on 0.81.0 and 0.84.0, and **SceneDelegate.swift** on 0.89.0. In the app’s Objective-C bridging header, add `#import "RNSplashScreen.h"`. Use an XIB named `LaunchScreen` with one top-level view, include it in the target’s resources and select it as the launch screen. The generator replaces the template storyboard. A storyboard with the same base name cannot be loaded by `showSplash`.

Place this immediately after `startReactNative(...)` in the delegate that owns the window.

```swift
if let window = window {
  RNSplashScreen.showSplash("LaunchScreen", inRootView: window)
}
```

This attaches a temporary view and lets the delegate return. Avoid adding a second `RNSplashScreen.show()` that waits for JavaScript. The example uses one window. Test multi-scene apps separately.

In [App.js](App.js), the first usable screen calls `SplashScreen.hide()` after mounting. If your app needs asynchronous startup work, make sure the error screen can dismiss the overlay too.

## What CI exercises

The [example checks](../.github/workflows/modern-examples.yml) generate both apps from the candidate archive. Android and iOS each check **Welcome home**, tap once, resume and tap again. Android then rebuilds with the [regression fixture](../tests/android-release) to exercise a second show, one hide and Activity recreation. On iOS, CI also instruments the Swift call to check that the added view leaves the window. Run `node examples/create.mjs ../Splash84 0.84.0` to try RN 0.84.0. CI upgrades a 3.4.0 installation on that template and checks both architectures on RN 0.81.0. See also the [legacy Android test](../.github/workflows/android-release.yml).

## 中文

下面会生成一个已接入启动屏的独立项目。如果已有应用，直接看[接入指南](../README.zh.md#安装说明)。

准备 Git、Node 24、npm 和 tar。按[环境指南](https://reactnative.dev/docs/set-up-your-environment)配置一个平台即可。

- **Android** · 默认示例使用 JDK 17，在 Android Studio 的 SDK Manager 中勾选 **Show Package Details**，安装 SDK Platform 37 和 Build-Tools 37.0.0。在 Device Manager 中启动一个模拟器，执行 `adb devices`，确认状态为 `device`。编译用的 SDK 和模拟器版本可以不同，自动化测试用的是 Android 15（API 35）。
- **iOS** · 需要 Mac、Xcode 26、iPhone 模拟器运行时及 CocoaPods。执行 `pod --version` 确认安装成功。

**终端 1** · 在空目录执行下列命令。如果已克隆仓库，请在仓库根目录跳过前两行。`examples/create.mjs` 只在源码仓库里。把应用放在仓库外的同级目录，避免 Metro 同时扫描两个项目。

```sh
git clone --depth 1 https://github.com/crazycodeboy/react-native-splash-screen.git rnss-guide
cd rnss-guide
node examples/create.mjs ../SplashDemo
cd ../SplashDemo
npm install --ignore-scripts
npm start
```

保持 Metro 运行。**终端 2** · 在与 `rnss-guide` 同级的 `SplashDemo` 文件夹里打开终端，按平台选下面一组命令。首次构建需要下载原生依赖，可能要等几分钟。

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

完全退出应用，再点图标冷启动。**Hello** 可能一闪而过。看到 **Welcome home** 后点击 **Taps 0**，数字应变成 **1**。回到系统桌面，保留后台进程，重新打开应用再点一次，数字应变成 **2**。

### 常见问题

- 提示 `Already exists` 时，直接打开已有的示例，或换一个新目录名并在两个终端使用同一路径。生成器不会覆盖已有文件。
- 连不上 Metro 或提示 8081 端口占用时，确认终端 1 运行的是本次生成的 `SplashDemo`。先停掉自己之前启动的 Metro，再从新目录执行 `npm start`。
- 找不到 Android SDK 或设备时，检查 `ANDROID_HOME`、SDK Platform 37 和 `adb devices` 输出。
- iOS 缺少 Pods 时，在 `SplashDemo/ios` 中运行 `pod install`，使用 Xcode 时打开 `HelloWorld.xcworkspace`。

### 对照源码

在生成的项目里执行 `npm ls react-native react-native-splash-screen --depth=0` 查看版本。各版本示例都使用当前仓库的本地打包快照，并从包中复制启动屏模板。源码改动后需在新目录重新生成。新项目请优先使用默认的 RN 0.89.0 示例。

运行 `node examples/create.mjs ../Splash84 0.84.0` 可以生成 RN 0.84.0 示例。CI 在此模板上从 3.4.0 升级，并在 RN 0.81.0 上覆盖新旧两种架构。

如需复现旧项目问题，可从仓库根目录运行 `node examples/create.mjs ../SplashControl 0.81.0`，然后进入 `SplashControl`，从 `npm install --ignore-scripts` 这一步继续。

- **Android** · RN 0.81.0 的编译配置是 SDK Platform 36 和 Build-Tools 36.0.0。所有示例的包名都是 `com.helloworld`，需要共存时请用两个模拟器。
- **iOS** · 对照组使用 Xcode 16.4，旧模板的 `fmt` 依赖在 [Xcode 26 上编译失败](https://github.com/crazycodeboy/react-native-splash-screen/actions/runs/49009703111/job/150745614616)。

### 原生入口

- Android 在 `MainActivity.kt` 中显示启动屏，保留模板原有的 React 代理。
- iOS 的 RN 0.81.0 和 0.84.0 模板在 `AppDelegate.swift` 中启动，0.89.0 模板在 `SceneDelegate.swift` 中启动。在创建窗口的代理中调用[Swift 示例](#native-entry-points)，使用已加入应用资源的单根视图 XIB。这样启动回调可以直接返回。不要再叠加调用会等待 JS 的 `show()`。
- JS 在首页挂载后调用一次 `hide()`。冷启动后点击按钮，确认计数从 0 变成 1，切到后台再返回，重新点击。

The [original RN 0.62.3 example](https://github.com/crazycodeboy/react-native-splash-screen/tree/v3.3.1/examples) is preserved for reference.
