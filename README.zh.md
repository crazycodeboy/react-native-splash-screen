<h1 align="center"><img src="https://raw.githubusercontent.com/crazycodeboy/react-native-splash-screen/eb32285d5e3c23cb3ae3e34877fcf036ddd95180/screenshot/readme/sunrise.webp" width="60" align="middle" alt="">React Native Splash Screen</h1>

<p align="center">
  轻松管理 Android 和 iOS 启动屏，减少应用启动时的白屏闪烁。<br>
  <a href="./README.md" title="Switch to English">English</a>&ensp;·&ensp;<strong>简体中文</strong>
</p>

<p align="center">
  <a href="https://www.npmjs.com/package/react-native-splash-screen"><img src="https://img.shields.io/npm/v/react-native-splash-screen.svg?color=f48924" alt="npm 最新版本"></a>
  <a href="https://github.com/crazycodeboy/react-native-splash-screen/actions/workflows/modern-examples.yml"><img src="https://img.shields.io/github/actions/workflow/status/crazycodeboy/react-native-splash-screen/modern-examples.yml?event=pull_request&amp;label=examples" alt="Android 和 iOS 示例检查"></a>
  <a href="https://github.com/crazycodeboy/react-native-splash-screen/blob/master/LICENSE"><picture><source media="(max-width: 370px)" srcset="https://img.shields.io/badge/MIT-1478da.svg"><img src="https://img.shields.io/badge/license-MIT-1478da.svg" alt="MIT 许可证"></picture></a>
  <a href="https://github.com/crazycodeboy/react-native-splash-screen" title="在仓库顶部点 Star 收藏这个项目"><img alt="Star 收藏项目" src="https://img.shields.io/github/stars/crazycodeboy/react-native-splash-screen?label=%E2%98%85%20Star&amp;style=flat&amp;labelColor=253547&amp;color=FFD258"></a>
  <a href="https://github.com/crazycodeboy" title="打开 @crazycodeboy 的 GitHub 主页，点击 Follow 关注我"><picture><source media="(max-width: 359px)" srcset="https://img.shields.io/github/followers/crazycodeboy?label=Follow&amp;style=flat&amp;labelColor=07599E&amp;color=72CFFA">
    <img alt="Follow @crazycodeboy" src="https://img.shields.io/github/followers/crazycodeboy?label=Follow%20%40crazycodeboy&amp;style=flat&amp;logo=github&amp;logoColor=white&amp;labelColor=07599E&amp;color=72CFFA"></picture></a>
</p>

<picture>
  <source media="(max-width: 600px)" srcset="https://raw.githubusercontent.com/crazycodeboy/react-native-splash-screen/eb32285d5e3c23cb3ae3e34877fcf036ddd95180/screenshot/readme/first-tap-mobile.webp">
  <img src="https://raw.githubusercontent.com/crazycodeboy/react-native-splash-screen/eb32285d5e3c23cb3ae3e34877fcf036ddd95180/screenshot/readme/first-tap.webp" alt="示例启动时显示 Hello，进入 Welcome home 后点击按钮，计数从 Taps 0 变为 Taps 1。">
</picture>

<p align="center">
  <a href="https://github.com/crazycodeboy/react-native-splash-screen/blob/bfe67899bc1e1e7d9a0b3ecf817a7b77099341b5/docs/project-stats.md#github-话题排名"><img src="https://raw.githubusercontent.com/crazycodeboy/react-native-splash-screen/bfe67899bc1e1e7d9a0b3ecf817a7b77099341b5/screenshot/readme/badges/splashscreen.zh.svg" width="262" alt="GitHub splashscreen 话题，按 Star 数在 526 个仓库中排第 1，2026 年" title="在 526 个公开仓库中排第 1，查看排名依据"></a>
  <a href="https://github.com/crazycodeboy/react-native-splash-screen/blob/bfe67899bc1e1e7d9a0b3ecf817a7b77099341b5/docs/project-stats.md#github-话题排名"><img src="https://raw.githubusercontent.com/crazycodeboy/react-native-splash-screen/bfe67899bc1e1e7d9a0b3ecf817a7b77099341b5/screenshot/readme/badges/react-native.zh.svg" width="262" alt="GitHub React Native 话题，按 Star 数排在前 0.2%，2026 年" title="70,138 个公开非 Fork 仓库中排第 94，查看排名依据"></a>
  <a href="https://github.com/crazycodeboy/react-native-splash-screen/blob/bfe67899bc1e1e7d9a0b3ecf817a7b77099341b5/docs/project-stats.md#npm-下载量"><img src="https://raw.githubusercontent.com/crazycodeboy/react-native-splash-screen/bfe67899bc1e1e7d9a0b3ecf817a7b77099341b5/screenshot/readme/badges/npm.zh.svg" width="262" alt="npm 累计下载超过 4200 万次" title="42,964,906 次下载，查看每年数据"></a>
</p>

> 🤖 **用 Claude Code / Codex / Cursor 写 React Native？** 欢迎试用开源的 **[awesome-mobile-agent-skills](https://github.com/crazycodeboy/awesome-mobile-agent-skills)**（含新架构兼容性体检、原生桥接/启动屏防踩坑、包体积瘦身与双商店提审预检：`npx skills add crazycodeboy/awesome-mobile-agent-skills`）。

<a name="从这里开始"></a>
<a name="安装说明"></a>

## 快速接入

```sh
npm install react-native-splash-screen
```

[3.5.0 迁移指南](#升级) · 新架构与旧桥接

[Android](#android-启动布局) · [iOS](#ios) · [Expo](#原生配置) · [运行示例](#演示)

## 工作原理

![原生启动屏覆盖在 React 页面上，调用 SplashScreen.hide() 后移除覆盖层。](https://raw.githubusercontent.com/crazycodeboy/react-native-splash-screen/eb32285d5e3c23cb3ae3e34877fcf036ddd95180/screenshot/readme/how-it-works.webp)

原生代码在 JS 加载时显示启动屏。完成平台配置后，在首个可操作的页面[调用 `SplashScreen.hide()`](#使用说明)。如果加载失败，也要在错误页隐藏启动屏，让用户能点按重试。

[Android 首页已经显示，为什么点不动？](https://github.com/crazycodeboy/react-native-splash-screen/blob/master/docs/android-startup.md#中文)<br>
[关注 @crazycodeboy](https://github.com/crazycodeboy)，阅读更多 React Native 排障笔记。

[兼容性](#兼容性) · [常见问题](#常见问题) · [API](#api) · [升级](#升级) · [版本记录](https://github.com/crazycodeboy/react-native-splash-screen/releases)

## 原生配置

本指南适用于有 `android/` 或 `ios/` 目录的项目。Expo Go 无法加载这个原生模块。Expo 项目需要[开发构建](https://docs.expo.dev/develop/development-builds/introduction/)和相应的原生配置。

改动前先确认应用能正常运行。在应用根目录（`package.json` 所在目录）执行[安装命令](#快速接入)，然后核对版本。

```sh
npm ls react-native-splash-screen --depth=0
```

从 3.3.4 起，安装包自带 Android XML 和 iOS XIB 模板。把需要的文件复制到应用中再修改。使用早期版本时，下文也提供了 XML 和 XIB 下载链接。

已启用自动链接的项目由 React Native 注册模块，iOS 构建前还需安装 Pods。原生改动后要重新构建应用，单靠刷新 JS 不会生效。[查看升级说明](#升级)

<details>
<summary>未启用自动链接的旧版项目</summary>

可使用旧版 React Native CLI 对应的链接命令，也可以按下面的步骤手动集成。两种方法选一种即可。

**Android**

1. 在 `android/settings.gradle` 中引入本库。

```groovy
include ':react-native-splash-screen'
project(':react-native-splash-screen').projectDir = new File(rootProject.projectDir, '../node_modules/react-native-splash-screen/android')
```

2. 在 `android/app/build.gradle` 的 `dependencies` 中添加这一行。

```groovy
implementation project(':react-native-splash-screen')
```

3. 在 `MainApplication.java` 顶部添加以下导入，并在 `getPackages()` 返回的列表中加入 `new SplashScreenReactPackage()`。保留已有的包和宿主方法。

```java
import org.devio.rn.splashscreen.SplashScreenReactPackage;
```

**iOS**

如果现有 Podfile 已提供 `React-Core`，在 `ios/Podfile` 的应用 target 内添加下列依赖，然后在 `ios/` 中运行 `pod install`。

```ruby
pod 'react-native-splash-screen', :path => '../node_modules/react-native-splash-screen'
```

未使用 CocoaPods 时，可在 Xcode 项目中手动添加 `node_modules/react-native-splash-screen/ios/SplashScreen.xcodeproj`，然后在 **Build Phases → Link Binary With Libraries** 中链接 `libSplashScreen.a`。如果找不到 `RNSplashScreen.h`，在应用 target 的 **Header Search Paths** 中添加 `$(SRCROOT)/../node_modules/react-native-splash-screen/ios`。这里假设 Xcode 项目位于 `ios/`。

</details>

选择 [Android](#android-启动布局) 或 [iOS](#ios) 完成配置，然后继续[配置 JS](#使用说明)。

### Android 启动布局

将 `node_modules/react-native-splash-screen/examples/launch_screen.xml` 复制到 `android/app/src/main/res/layout/launch_screen.xml`。没有 `layout` 目录时先创建。目标文件已存在时，请保留原有设计。

如果安装包里没有这个文件，在目标位置新建同名文件，填入下方 XML 即可，无需额外图片。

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

### Android 启动入口

在 `android/app/src/main/java/` 下按文件名搜索 `MainActivity.kt` 或 `MainActivity.java`，子目录取决于应用包名。保留原来的类、React 代理和包名声明，只按文件后缀选择一种语言。

**Kotlin** · 把以下两行放在文件顶部已有的 import 区域，跳过已导入的类。

```kotlin
import android.os.Bundle
import org.devio.rn.splashscreen.SplashScreen
```

在 `class MainActivity` 的大括号内，**没有 `onCreate` 时**才添加下面的完整方法。已有该方法时，只在原有的 `super.onCreate(...)` 前加 `SplashScreen.show(this)`。如果原来传的是 `null`，请保留它。

```kotlin
override fun onCreate(savedInstanceState: Bundle?) {
    SplashScreen.show(this)
    super.onCreate(savedInstanceState)
}
```

<details>
<summary>Java · 使用 MainActivity.java 时展开</summary>

在文件顶部补充缺少的导入。

```java
import android.os.Bundle;
import org.devio.rn.splashscreen.SplashScreen;
```

如果已有 `onCreate`，只在原有的父类调用前添加 `SplashScreen.show(this);`。否则在 `MainActivity` 类中添加下面的方法。

```java
@Override
protected void onCreate(Bundle savedInstanceState) {
    SplashScreen.show(this);
    super.onCreate(savedInstanceState);
}
```

</details>

下一步，[在 JS 中隐藏启动屏](#使用说明)。

### iOS

在 Xcode 中打开应用工程。如果 CocoaPods 已生成 `.xcworkspace`，请打开它。以下示例适用于单窗口应用。

**已有 LaunchScreen.storyboard？** 如果安装的 `RNSplashScreen.h` 包含 `allowRedisplay:`，可直接沿用启动 Storyboard。确认应用 target 已勾选该文件，入口控制器勾选 **Is Initial View Controller**，无需设置同名 Storyboard ID。保留静态启动画面，跳到下方 Swift 或 Objective-C 步骤。

**使用 XIB（含 3.3.4 及更早版本）**

1. 将 `node_modules/react-native-splash-screen/examples/LaunchScreen.xib` 复制到应用的 iOS 源码目录，与代理文件放在一起。已有单根视图的同名 XIB 时可沿用。旧版本可打开 [LaunchScreen.xib 示例](https://github.com/crazycodeboy/react-native-splash-screen/blob/v3.3.3/examples/LaunchScreen.xib)，点击 **Download raw file** 下载。
2. 在 Xcode 中将文件加入应用 target。在 **Target Membership** 中勾选应用，确认 **Build Phases → Copy Bundle Resources** 里只有一条对应记录。将 **Launch Screen File** 设为 `LaunchScreen`。
3. 切换到 XIB 时，取消同名 Storyboard 的应用 target 勾选。两者同时存在时，库优先加载 XIB。

#### Swift 接入

1. 在应用 target 的 **Build Settings** 搜索 **Objective-C Bridging Header**。有桥接头就沿用。如果为空，在 Swift 代理文件旁创建 `Bridging-Header.h`。例如项目名是 HelloWorld 时，该设置可填 `HelloWorld/Bridging-Header.h`。在头文件中加入下列代码。

```objc
#import "RNSplashScreen.h"
```

2. 在 Swift 文件中搜索 `startReactNative(`。RN 0.89.0 模板在 `SceneDelegate.swift`，RN 0.81.0 和 0.84.0 模板在 `AppDelegate.swift`。把下面的代码放在该调用的**右括号之后**、当前方法返回之前。

```swift
if let window = window {
    RNSplashScreen.showSplash("LaunchScreen", inRootView: window)
}
```

接下来[配置 JS](#使用说明)。Swift 项目可跳过下面的 Objective-C 小节。

#### Objective-C 与 Objective-C++ 接入

使用 RCTAppDelegate 的项目可在 AppDelegate.mm 中导入 `RNSplashScreen.h`。保留模块名和初始属性等配置，将原来直接返回父类结果的那一行改为下面的代码。确保应用目标包含上文选择的启动资源。

```objc
BOOL ready = [super application:application didFinishLaunchingWithOptions:launchOptions];
if (ready && self.window) {
    [RNSplashScreen showSplash:@"LaunchScreen" inRootView:self.window];
}
return ready;
```

如果你的项目自己创建根视图，请在创建后把它传给 `showSplash:inRootView:`。此方式不等待 JS，可在首屏或错误页准备好后调用 `hide()`。不要同时调用 `[RNSplashScreen show]`。

旧版 `show` 会在启动回调里等待 JS。3.3.2 在没有收到隐藏信号时可能一直等待。从 3.3.3 起，这段等待限制在约两秒，启动较慢时可能先看到应用背景。使用 `showSplash` 时，遮罩会保留到调用 `hide()` 或 JS 加载失败。

## 使用说明

### JavaScript

在刚创建的项目里，可用下面的代码测试。找到 `index.js` 导入的根组件文件 `App.tsx` 或 `App.js`，使用已有的那一个。已有业务页面时请保留原页面，只把导入和 `useEffect` 逻辑合入第一个可操作的页面。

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

启动屏由原生代码显示一次即可。如果首屏依赖网络，错误页或重试页也要能调用 `hide()`，避免断网后一直遮住界面。

## 运行和验证

在项目根目录打开终端，运行 `npm start` 并保持运行。在同一目录再打开一个终端，按平台选择下表中的步骤。已有项目若使用其他脚本名，请使用项目自己的命令。

| 平台 | 在第二个终端执行 |
| --- | --- |
| Android | 运行 `adb devices`，确认一个设备的状态为 `device`，再运行 `npm run android`。 |
| iOS（macOS） | 依次运行 `cd ios`、`pod install`、`cd ..`、`npm run ios`。若使用 Bundler，先用 `bundle install` 安装依赖，并把安装 Pods 的命令换成 `bundle exec pod install`。 |

完全退出应用，再点图标冷启动。使用上面的测试页面时，点击按钮，确认数字从 **0** 变成 **1**。切到后台再回来，确认还能点击。如果首页依赖网络，再断网冷启动一次，确认能操作重试页。

## 常见问题

| 现象 | 先检查这里 |
| --- | --- |
| `SplashScreen` 为 null 或 undefined | 在项目根目录运行 `npx react-native config`，检查 dependencies 里是否有 `react-native-splash-screen`。iOS 需安装 Pods，两个平台都需重新构建原生应用。 |
| 一直停留在启动图 | 确认调用 `hide()` 的页面真的挂载了。先用[测试页面](#使用说明)验证，再恢复启动请求。 |
| Android 找不到布局或图片 | 先用[纯文字布局](#android-启动布局)，核对路径、大小写和文件名。 |
| iOS 找不到 `RNSplashScreen.h` 或 XIB | 核对 Pods 工作区、[桥接头](#swift-接入)、应用 target 及 `LaunchScreen` 大小写。 |

如果 Android 12 及以上设备出现的是两张**先后播放**的启动画面，请检查[系统启动屏和启动主题](https://developer.android.com/develop/ui/views/launch/splash-screen/migrate)。多调用一次 `hide()` 无法改变系统启动屏。

[启动故障排查](https://github.com/crazycodeboy/react-native-splash-screen/blob/master/docs/launch-checks.md#中文) · [技术复盘 · 首页渲染了，为什么点不动？](https://github.com/crazycodeboy/react-native-splash-screen/blob/master/docs/android-startup.md#中文)

### 升级 React Native 后 Android 构建失败

| 构建日志里的第一条错误 | 排查方法 |
| --- | --- |
| `support-compat` 和 `androidx.core` 出现 `Duplicate class android.support.v4…` | 使用下方命令检查哪个依赖引入了旧版 Support Library。 |
| `:react-native-splash-screen` 报 `Namespace not specified` | 检查库的 `android/build.gradle`。[AGP 8](https://developer.android.com/build/releases/agp-8-0-0-release-notes#namespace-dsl) 要求库模块声明自己的命名空间 `org.devio.rn.splashscreen`。应用自身的命名空间保持不变。 |
| `proguard-android.txt` 不再受支持 | 如果是本库报错，请升级到 3.3.2 或更高版本并重新构建。如果是其他模块报错，检查它是否还在使用旧规则文件。见 [AGP 9 变更说明](https://developer.android.com/build/releases/agp-9-0-0-release-notes)。 |

在应用的 `android/` 目录运行以下命令。Windows 下把 `./gradlew` 换成 `.\gradlew.bat`。

```sh
./gradlew :app:dependencyInsight --configuration releaseRuntimeClasspath --dependency support-compat
```

使用 3.3.0 时，可能看到 `react-native-splash-screen → appcompat-v7 → support-compat` 这条依赖链。3.3.1 会在 `android.useAndroidX=true` 时选择 AndroidX AppCompat，并为旧项目保留 Support Library。如果还有其他库引入 `support-compat`，请逐条检查。相关案例见 [#652](https://github.com/crazycodeboy/react-native-splash-screen/issues/652) 和 [#672](https://github.com/crazycodeboy/react-native-splash-screen/issues/672)。

## 升级

### 3.5.0 · 新架构与旧桥接

**从 3.4.0 升级？** 启动布局、原生入口和现有的 `show()`、`hide()` 调用都可以保留。新架构项目会使用包内的 Codegen 接口定义。旧架构项目可以先升级这个库，应用架构保持不变。

1. 保存当前的依赖清单和锁文件。在应用根目录运行 `npm install --save-exact react-native-splash-screen@3.5.0`，也可以用项目现有的包管理器锁定同一版本。
2. **Android** · 沿用应用现有的 React Native Gradle 配置。只注册一次，已启用自动链接时请移除重复的手动注册。RN 0.81 依据 `newArchEnabled` 选择架构。[RN 0.82 及以上](https://reactnative.dev/blog/2025/10/08/react-native-0.82)即使没有该开关也使用新架构。构建时由 Gradle 生成接口。
3. **iOS** · 在 `ios/` 中运行 `pod install`，使用 Bundler 时运行 `bundle exec pod install`。确认 `Podfile.lock` 中的版本已更新，再打开工作区。手动链接的旧项目可继续使用包内的 Xcode 工程。如果项目直接引用了 `RNSplashScreen.m`，请将引用改为 `RNSplashScreen.mm`，头文件保持不变。使用 Codegen 时请通过 CocoaPods 集成。
4. 重新构建两个平台的原生应用，[验证冷启动和回前台后的点击](#运行和验证)。如果开启了 iOS 再次显示，再确认连续显示两次后隐藏一次就能点击。只更新 JS 无法安装原生模块。

**排查** · 如果找不到 `NativeSplashScreenSpec` 或生成的 iOS 头文件，先确认包内有 `node_modules/react-native-splash-screen/src/specs/NativeSplashScreen.ts`，再用 `npx react-native config` 检查依赖注册，重新构建 Android 或安装 Pods。自定义 Gradle 目录的项目还要检查应用和库是否解析到同一份 React Native。

**回退** · 一起恢复升级前的依赖清单、锁文件和手动添加的源码引用。按锁文件安装依赖（npm 项目使用 `npm ci`），按需重新安装 Pods，再重新构建原生应用。原先使用 3.4.0 的项目也可以锁定 `react-native-splash-screen@3.4.0`。

### 3.4.0 · iOS 启动资源

可以保留已设置初始控制器的静态 Storyboard，也可以继续使用 XIB。同名时优先加载 XIB。需要[再次显示启动图](#ios-redisplay)时再显式开启。

### 3.3.4 · 安装包自带启动屏模板

安装依赖后即可直接复制 Android XML 和 iOS XIB。已接入的项目可以保留自定义布局，原有的 `show`、`hide` 调用无需修改。[示例测试](https://github.com/crazycodeboy/react-native-splash-screen/pull/691/checks)在 RN 0.81.0 和 0.89.0 上使用包内的模板。

### 3.3.3 · Android 启动窗口清理与 iOS 启动保护

**Android** 销毁 Activity 时会一并关闭它的启动弹窗，即使 JS 还没来得及调用 `hide()`。如果系统拒绝窗口令牌，应用会跳过这次弹窗，继续启动。

**iOS** 旧接口 `[RNSplashScreen show]` 会在收到隐藏信号时结束等待。若始终没有收到信号，约两秒后也会返回。慢启动时可能提前看到应用背景。要等到首屏就绪再隐藏启动图，请使用 [XIB 方式](#swift-接入)，再由 JS 调用 `hide()`。

升级时只移除本次修复覆盖的补丁。使用 CocoaPods 的项目先在 `ios/` 目录执行 `pod install`，再重新构建原生应用。

## 兼容性

查看 [3.5.0 检查记录](https://github.com/crazycodeboy/react-native-splash-screen/pull/697/checks)。下表列出 CI 在模拟器上运行的 Release 构建。依赖范围内其他较早的 RN 版本仍需要在自己的应用中验证。

| React Native | Android | iOS |
| --- | --- | --- |
| 0.89.0 | TurboModule | TurboModule · SceneDelegate |
| 0.84.0 | 从 3.4.0 升级，不设置架构开关 | 从 3.4.0 升级 Pods · AppDelegate |
| 0.81.0 | 旧桥接与 TurboModule | 旧桥接与 TurboModule · AppDelegate |
| 0.75.4 | 旧桥接 | 未测试 |

## Android 样式调整

### 自定义图片

如果要使用图片，请先把 `launch_screen.png` 放在 `android/app/src/main/res/drawable/`，再将上面的布局替换为下方 XML。`centerCrop` 会保持宽高比并裁剪边缘，需要显示整张图片时可改用 `fitCenter`。

```xml
<ImageView xmlns:android="http://schemas.android.com/apk/res/android"
    android:layout_width="match_parent"
    android:layout_height="match_parent"
    android:src="@drawable/launch_screen"
    android:scaleType="centerCrop" />
```

**启动时短暂白屏或 Android 8.0 崩溃**

让窗口背景、启动布局和首屏使用一致的背景色。在 Android 8.0 上，方向固定的 Activity 配合透明窗口可能导致[启动崩溃](https://github.com/crazycodeboy/react-native-splash-screen/issues/224)。如果主题中添加过 `android:windowIsTranslucent`，请先移除该设置，在原设备上冷启动验证。横屏可以使用同名的 `res/layout-land/launch_screen.xml`，同时保留默认布局。

**可选的自定义主题**

要自定义弹窗，请将下面的样式添加到 `android/app/src/main/res/values/styles.xml` 的 `<resources>` 内。请在启动布局中设置可见背景色。在 Android 15 上，[以 API 35 为目标的应用](https://developer.android.com/about/versions/15/behavior-changes-15)会绘制到状态栏下方，仅设置主题颜色无法指定状态栏背景。

```xml
<style name="SplashScreenTheme" parent="SplashScreen_SplashTheme">
    <item name="android:colorBackground">#14394C</item>
</style>
```

在 `MainActivity` 中用下面这行替换默认的 `show(this)`。

```java
SplashScreen.show(this, R.style.SplashScreenTheme, false);
```

## API

| 调用 | 用法 |
| --- | --- |
| `SplashScreen.show(this)` | Android 启动 Activity 中调用一次 |
| `SplashScreen.show(this, true)` | Android 使用全屏主题 |
| `SplashScreen.show(this, R.style.SplashScreenTheme, false)` | Android 3.3.x 使用[自定义主题](#android-样式调整)，不主动请求全屏 |
| `SplashScreen.hide()` | JavaScript 在首页或降级页准备好后调用 |

<a name="ios-redisplay"></a>

### iOS 可选功能 · 再次显示启动图

默认接入只显示一次。要让 JS 在启动后再次显示启动图，请先确认安装的头文件提供 `allowRedisplay:`（3.3.4 及更早版本不支持）。用以下调用替换上文的原生显示调用，重新安装 Pods 并重新构建应用。

```swift
RNSplashScreen.showSplash("LaunchScreen", inRootView: window, allowRedisplay: true)
```

```objc
[RNSplashScreen showSplash:@"LaunchScreen" inRootView:self.window allowRedisplay:YES];
```

首次启动仍只需在首屏可用时调用 `SplashScreen.hide()`。之后在前台调用 `SplashScreen.show()`，并在操作结束时用 `finally` 调用 `SplashScreen.hide()`。重复显示只需隐藏一次。

只支持一个活动宿主。切换窗口后，请在新宿主上重新调用原生方法。宿主已隐藏、已脱离窗口或窗口不在前台时，JS 重显不会生效。资源名不含扩展名。找不到资源时，应用继续启动，不添加遮罩。

## 测试

从源码根目录使用 JDK 17 和 Gradle 8.14.3 运行 `gradle -p tests/android test`。测试通过 Robolectric 在 API 28 和 35 上运行库中的 Java 代码，覆盖重复调用、后台线程提交的调用和 Activity 切换。测试使用系统资源，仍需在实际 App 中验证 React Native 构建、自定义资源及系统启动画面。

### Android 正式构建测试

[工作流](https://github.com/crazycodeboy/react-native-splash-screen/actions/workflows/android-release.yml)使用 React Native 0.75.4、Hermes 和旧架构构建 Release APK。[测试应用](https://github.com/crazycodeboy/react-native-splash-screen/tree/master/tests/android-release)在 API 35 x86_64 模拟器上刻意从 Kotlin 和 JavaScript 各调用一次 `show()`。测试看到启动屏后，通知 JS 调用一次 `hide()`，点击首页，切到后台再返回，最后重建 Activity 并重复验证。正常业务代码只需保留原生的 `show()`。

请在自己的主题、设备和架构上复测。其他配置的实测结果见[兼容性](#兼容性)。

### Jest

使用 React Native Babel 预设的 Jest 项目可将下方模拟模块放在 `__mocks__/react-native-splash-screen.js`，在测试中调用 `jest.mock('react-native-splash-screen')`。

```javascript
export default {show: jest.fn(), hide: jest.fn()};
```

<a name="先跑示例"></a>

## 演示

示例已配好 Android（Kotlin）和 iOS（Swift）的启动屏。已有项目可直接看[快速接入](#快速接入)。

准备 Git、Node 24、npm 和 tar，按[环境搭建指南](https://reactnative.dev/docs/set-up-your-environment)配置一个平台即可。Android 请在 Android Studio 中安装 SDK Platform 37 和 Build-Tools 37.0.0，配置 JDK 17 并启动模拟器。iOS 需要 macOS、Xcode 26、iPhone 模拟器和 CocoaPods。

**终端 1** · 在空文件夹中逐行执行以下命令。如果某一步报错，先停下来查看[示例常见问题](https://github.com/crazycodeboy/react-native-splash-screen/tree/master/examples#常见问题)。最后一条命令会启动 Metro，为应用提供 JS 代码，请保持这个终端运行。

```sh
git clone --depth 1 https://github.com/crazycodeboy/react-native-splash-screen.git rnss-guide
cd rnss-guide
node examples/create.mjs ../SplashDemo
cd ../SplashDemo
npm install --ignore-scripts
npm start
```

**终端 2** · 在新生成的 `SplashDemo` 文件夹中打开终端。它和 `rnss-guide` 是同级目录。下面两种方式选一种。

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

看到 **Welcome home** 后点击 **Taps 0**，计数应变成 **Taps 1**。回到系统桌面，再打开应用，确认按钮仍可点击。启动时的 **Hello** 可能一闪而过。示例已完成接入，无需重复配置。[示例指南](https://github.com/crazycodeboy/react-native-splash-screen/tree/master/examples#中文)列出了 SDK 版本、常见报错和需要对照的文件。

## 贡献

遇到构建失败、首屏无法点击、连续出现两个启动画面或深链接异常，可以先看[按现象排查启动问题](https://github.com/crazycodeboy/react-native-splash-screen/blob/master/docs/launch-checks.md#中文)。

反馈启动屏卡住的问题时，请附上 React Native 版本、本库版本、设备系统及 `show` 和 `hide` 的调用位置。最小复现或一段正式构建录屏有助于区分弹窗残留和 Android 系统启动屏。欢迎提交 Pull Request。

---

[原作者的启动白屏教程](https://github.com/crazycodeboy/RNStudyNotes/blob/master/React%20Native%20%E9%97%AE%E9%A2%98%E5%8F%8A%E8%A7%A3%E5%86%B3%E6%96%B9%E6%A1%88%E5%90%88%E9%9B%86/React%20Native%20%E5%90%AF%E5%8A%A8%E7%99%BD%E5%B1%8F%E9%97%AE%E9%A2%98%E8%A7%A3%E5%86%B3%E6%95%99%E7%A8%8B/React%20Native%20%E5%90%AF%E5%8A%A8%E7%99%BD%E5%B1%8F%E9%97%AE%E9%A2%98%E8%A7%A3%E5%86%B3%E6%95%99%E7%A8%8B.md) · [Flutter 启动屏](https://github.com/crazycodeboy/flutter_splash_screen) · [MIT 许可证](https://github.com/crazycodeboy/react-native-splash-screen/blob/master/LICENSE)
