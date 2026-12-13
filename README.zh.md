# react-native-splash-screen

[![npm](https://img.shields.io/npm/v/react-native-splash-screen.svg)](https://www.npmjs.com/package/react-native-splash-screen)
[![MIT](https://img.shields.io/badge/license-MIT-blue.svg)](https://github.com/crazycodeboy/react-native-splash-screen/blob/master/LICENSE)

在 Android 和 iOS 上保留启动画面，等 React Native 首屏准备好后再隐藏。

[English](https://github.com/crazycodeboy/react-native-splash-screen/blob/master/README.md) · [版本记录](https://github.com/crazycodeboy/react-native-splash-screen/releases) · [兼容性](#兼容性) · [iOS Swift](#swift-接入) · [Android 构建报错](#升级-react-native-后-android-构建失败) · [安装说明](#安装说明) · [使用说明](#使用说明) · [API](#api) · [测试](#测试)

## Android 调用 hide() 后启动屏仍然不消失？

**[3.3.2](https://github.com/crazycodeboy/react-native-splash-screen/releases/tag/v3.3.2) 修复了 AGP 9 下旧版 ProGuard 配置导致的构建失败。** 使用 3.3.1 升级 RN 0.89 时遇到这个错误，请升级本库并重新构建。

本版也包含 [3.3.1](https://github.com/crazycodeboy/react-native-splash-screen/releases/tag/v3.3.1) 的修复。Android 重复调用 `show()` 后只需一次 `hide()`，AndroidX 项目不再通过本库引入旧版 Support Library，并补齐了 AGP 8 要求的命名空间。

```sh
npm install react-native-splash-screen@3.3.2
```

1. 如果用过 `patch-package`，只移除本次修复覆盖的改动，保留其他定制。重新构建 Android 应用。
2. 用正式构建冷启动，点击首页按钮，再切到后台、返回前台并重新点击。
3. 暂时停留在 3.3.0 时，在 `MainActivity.onCreate` 的 `super.onCreate(...)` 前保留一次 `SplashScreen.show(this)`，移除 JS 中重复的 `show()`。首页或降级页准备好后调用 `SplashScreen.hide()`。

[技术复盘 · 首页渲染了，为什么点不动？](https://github.com/crazycodeboy/react-native-splash-screen/blob/master/docs/android-startup.md#中文)

如果 Android 12 及以上设备出现的是两张**先后播放**的启动画面，请检查[系统启动屏和启动主题](https://developer.android.com/develop/ui/views/launch/splash-screen/migrate)。多调用一次 `hide()` 无法改变系统启动屏。

如果这份排查说明帮到了你，欢迎 [Star 收藏项目](https://github.com/crazycodeboy/react-native-splash-screen)，也可以[关注作者 @crazycodeboy](https://github.com/crazycodeboy)，了解后续 React Native 维护实践。

## 兼容性

下表记录特定环境的正式构建结果。Android 模拟器上验证点击，iOS 模拟器上验证启动视图的挂载和移除。

| 环境 | 安装来源 | 验证结果 |
| --- | --- | --- |
| RN 0.75.4 · Android 15 旧架构 | 源码打包 | [冷启动、点击、恢复和 Activity 重建通过](#android-正式构建测试) |
| RN 0.81.0 · Android 15 Fabric | npm 3.3.1 | [重复显示后隐藏一次，首页可点击](https://github.com/crazycodeboy/react-native-splash-screen/actions/runs/49009090480/job/150743615695) |
| RN 0.81.0 · iOS 18.5 Fabric | npm 3.3.1 | [Swift AppDelegate 启动视图挂载、移除通过](https://github.com/crazycodeboy/react-native-splash-screen/actions/runs/49010093534/job/150746895101) |
| RN 0.89.0 · iOS 26.4.1 Fabric | npm 3.3.1 | [Swift SceneDelegate 启动视图挂载、移除通过](https://github.com/crazycodeboy/react-native-splash-screen/actions/runs/49009090480/job/150743615682) |
| RN 0.89.0 · Android AGP 9.2.1 | npm 3.3.1 | [旧版 ProGuard 配置导致构建失败](https://github.com/crazycodeboy/react-native-splash-screen/actions/runs/49009090480/job/150743615663)，见 [#682](https://github.com/crazycodeboy/react-native-splash-screen/pull/682) |
| RN 0.89.0 · Android 15 Fabric | [#682](https://github.com/crazycodeboy/react-native-splash-screen/pull/682) 源码打包 | [构建、点击、后台恢复与重建通过](https://github.com/crazycodeboy/react-native-splash-screen/actions/runs/49009703111/job/150745614932) |

### 升级 React Native 后 Android 构建失败

| 构建日志里的第一条错误 | 排查方法 |
| --- | --- |
| `support-compat` 和 `androidx.core` 出现 `Duplicate class android.support.v4…` | 使用下方命令检查哪个依赖引入了旧版 Support Library。 |
| `:react-native-splash-screen` 报 `Namespace not specified` | 检查库的 `android/build.gradle`。[AGP 8](https://developer.android.com/build/releases/agp-8-0-0-release-notes#namespace-dsl) 要求库模块声明自己的命名空间 `org.devio.rn.splashscreen`。应用自身的命名空间保持不变。 |
| `proguard-android.txt` 不再受支持 | 如果是本库报错，请升级到 3.3.2 并重新构建。如果是其他模块报错，检查它是否还在使用旧规则文件。见 [AGP 9 变更说明](https://developer.android.com/build/releases/agp-9-0-0-release-notes)。 |

在应用的 `android/` 目录运行以下命令。Windows 下把 `./gradlew` 换成 `.\gradlew.bat`。

```sh
./gradlew :app:dependencyInsight --configuration releaseRuntimeClasspath --dependency support-compat
```

使用 3.3.0 时，可能看到 `react-native-splash-screen → appcompat-v7 → support-compat` 这条依赖链。3.3.1 会在 `android.useAndroidX=true` 时选择 AndroidX AppCompat，并为旧项目保留 Support Library。如果还有其他库引入 `support-compat`，请逐条检查。相关案例见 [#652](https://github.com/crazycodeboy/react-native-splash-screen/issues/652) 和 [#672](https://github.com/crazycodeboy/react-native-splash-screen/issues/672)。

## 演示
* [Examples](https://github.com/crazycodeboy/react-native-splash-screen/tree/master/examples)

![react-native-splash-screen-Android](https://raw.githubusercontent.com/crazycodeboy/react-native-splash-screen/v3.0.0/examples/Screenshots/react-native-splash-screen-Android.gif)
![react-native-splash-screen-iOS](https://raw.githubusercontent.com/crazycodeboy/react-native-splash-screen/v3.0.0/examples/Screenshots/react-native-splash-screen-iOS.gif)


## 安装说明

### 1. 安装依赖

```sh
npm install react-native-splash-screen
```

### 2. 连接原生模块

已启用自动链接的项目由 React Native 注册组件。iOS 使用 CocoaPods 的项目还需在 `ios/` 目录运行 `pod install`。接下来进行[原生配置](#原生配置)，手动重复注册可能导致模块冲突。

<details>
<summary>未启用自动链接的旧版项目</summary>

可使用旧版 React Native CLI 对应的链接命令，也可以按下面的步骤手动集成。两种方法选一种即可。

**Android:**

1.在你的 android/settings.gradle 文件中添加下列代码:
```
include ':react-native-splash-screen'
project(':react-native-splash-screen').projectDir = new File(rootProject.projectDir, '../node_modules/react-native-splash-screen/android')
```

2.在你的 android/app/build.gradle 文件中添加 `:react-native-splash-screen`：

代码如下：

```
...
dependencies {
    ...
    implementation project(':react-native-splash-screen')
}
```

3.更新你的MainApplication.java 文件，如下:

```java
public class MainApplication extends Application implements ReactApplication {

    private final ReactNativeHost mReactNativeHost = new ReactNativeHost(this) {
        @Override
        protected boolean getUseDeveloperSupport() {
            return BuildConfig.DEBUG;
        }

        @Override
        protected List<ReactPackage> getPackages() {
            return Arrays.<ReactPackage>asList(
                    new MainReactPackage(),
            new SplashScreenReactPackage()  //添加这一句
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

1. 在 XCode的项目导航视图中单击 `Libraries` ➜ `Add Files to [your project's name]`
2. 将 `SplashScreen.xcodeproj`添加到你的项目中,`node_modules` ➜ `react-native-splash-screen`  ➜ `SplashScreen.xcodeproj`

3.  在XCode中打开`Build Phases` ➜ `Link Binary With Libraries`将`libSplashScreen.a` 添加到你的项目中。
4.  如果在使用过过程中出现 `'SplashScreen.h' file not found`问题,你可以下面的代码添加到Header Search Paths中,步骤如下:


选择你的项目,TARGET  → Build Settings → Search Paths → Header Search Paths 添加:

      `$(SRCROOT)/../node_modules/react-native-splash-screen/ios`


</details>

### 原生配置

**Android:**

在 `MainActivity.kt` 中保留模板现有的 React 代理。添加以下导入，并将 `onCreate` 中的显示调用放在现有的 `super.onCreate(...)` 前面。

```kotlin
import android.os.Bundle
import org.devio.rn.splashscreen.SplashScreen

// Inside MainActivity
override fun onCreate(savedInstanceState: Bundle?) {
    SplashScreen.show(this)
    super.onCreate(savedInstanceState)
}
```

使用 `MainActivity.java` 的项目可按下面的方式接入。
```java
import android.os.Bundle;
import com.facebook.react.ReactActivity;
import org.devio.rn.splashscreen.SplashScreen;

public class MainActivity extends ReactActivity {
   @Override
    protected void onCreate(Bundle savedInstanceState) {
        SplashScreen.show(this);  // 添加这一句
        super.onCreate(savedInstanceState);
    }
    // ...other code
}
```

#### Swift 接入

1. 在应用的 Objective-C 桥接头文件中加入 `#import "RNSplashScreen.h"`。在 Xcode 的 Build Settings 中确认 Objective-C Bridging Header 指向该文件。
2. 把[单根视图的 LaunchScreen.xib](https://github.com/crazycodeboy/react-native-splash-screen/blob/2922693a5dd717152fc8c4cd966279e0be798551/examples/LaunchScreen.xib)加入应用目标和 Copy Bundle Resources。示例用它替换同名的 storyboard。此方法按名称加载 XIB。
3. 找到创建窗口并调用 `startReactNative(...)` 的代理。RN 0.81.0 模板用 `AppDelegate.swift`，0.89.0 模板用 `SceneDelegate.swift`。在启动调用之后、代理方法返回之前添加下方代码。

```swift
if let window = window {
    RNSplashScreen.showSplash("LaunchScreen", inRootView: window)
}
```

让代理正常返回。首页或错误页挂载后，在 JS 中调用一次 `SplashScreen.hide()`。不要再叠加下面的 Objective-C 调用。示例只覆盖单窗口。

#### Objective-C 与 Objective-C++ 接入

使用 RCTAppDelegate 的项目可在 AppDelegate.mm 中导入 `RNSplashScreen.h`。保留模块名和初始属性等配置，将原来直接返回父类结果的那一行改为下面的代码。确保应用目标包含上文的单根视图 XIB。

```objc
BOOL ready = [super application:application didFinishLaunchingWithOptions:launchOptions];
if (ready && self.window) {
    [RNSplashScreen showSplash:@"LaunchScreen" inRootView:self.window];
}
return ready;
```

如果你的项目自己创建根视图，请在创建后把它传给 `showSplash:inRootView:`。此方式不等待 JS，可在首屏或错误页准备好后调用 `hide()`。不要同时调用 `[RNSplashScreen show]`。

旧版 `show` 会在启动回调里等待 JS。3.3.2 在没有收到隐藏信号时可能一直等待。当前分支把这段等待限制在约两秒，启动较慢时可能先看到应用背景。这个限制不影响 XIB 方式。

## 使用说明

将 `react-native-splash-screen` 导入你的JS 文件。


`import SplashScreen from 'react-native-splash-screen'`

**Android:**

创建一个名为 launch_screen.xml 的布局文件来自定义你的启动屏幕。

```
<?xml version="1.0" encoding="utf-8"?>
<LinearLayout xmlns:android="http://schemas.android.com/apk/res/android"
    android:orientation="vertical" android:layout_width="match_parent"
    android:layout_height="match_parent"
    android:background="@drawable/launch_screen">
</LinearLayout>
```

**另外:**

你也可以启用app主题透明选项来解决在APP启动时因主题原因导致的短暂白屏的问题,具体步骤如下:

打开 `android/app/src/main/res/values/styles.xml`文件,添加 `<item name="android:windowIsTranslucent">true</item>`,如下 :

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


**更详细的介绍，可以查看 [examples](https://github.com/crazycodeboy/react-native-splash-screen/tree/master/examples)**

**iOS**

系统启动画面可以使用 storyboard 或 XIB。上面的 [Swift 接入](#swift-接入)示例用 XIB 在系统启动结束后继续显示同一画面。

**更详细的介绍，可以查看 [examples](https://github.com/crazycodeboy/react-native-splash-screen/tree/master/examples)**

把下面的组件作为首页。点击按钮确认计数变化。需要等待异步数据时，请在首页或错误页准备好后再隐藏启动屏。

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

| 调用 | 用法 |
| --- | --- |
| `SplashScreen.show(this)` | Android 启动 Activity 中调用一次 |
| `SplashScreen.show(this, true)` | Android 使用全屏主题 |
| `SplashScreen.show(this, R.style.SplashScreenTheme, false)` | Android 3.3.x 使用自定义主题，保留非全屏模式 |
| `SplashScreen.hide()` | JavaScript 在首页或降级页准备好后调用 |

JavaScript 也提供 `show()`。已有原生初始化时请避免重复调用。iOS 的启动流程不适合用来反复展示业务加载遮罩。

## 测试

从源码根目录使用 JDK 17 和 Gradle 8.14.3 运行 `gradle -p tests/android test`。测试通过 Robolectric 在 API 28 和 35 上运行库中的 Java 代码，覆盖重复调用、后台线程提交的调用和 Activity 切换。测试使用系统资源，仍需在实际 App 中验证 React Native 构建、自定义资源及系统启动画面。

### Android 正式构建测试

[工作流](https://github.com/crazycodeboy/react-native-splash-screen/actions/workflows/android-release.yml)使用 React Native 0.75.4、Hermes 和旧架构构建 Release APK。[测试应用](https://github.com/crazycodeboy/react-native-splash-screen/tree/master/tests/android-release)在 API 35 x86_64 模拟器上刻意从 Kotlin 和 JavaScript 各调用一次 `show()`。测试看到启动屏后，通知 JS 调用一次 `hide()`，点击首页，切到后台再返回，最后重建 Activity 并重复验证。正常业务代码只需保留原生的 `show()`。

请在自己的主题、设备和架构上复测。其他配置的实测结果见[兼容性](#兼容性)。

## 贡献

遇到构建失败、首屏无法点击、连续出现两个启动画面或深链接异常，可以先看[按现象排查启动问题](https://github.com/crazycodeboy/react-native-splash-screen/blob/master/docs/launch-checks.md#中文)。

反馈启动屏卡住的问题时，请附上 React Native 版本、本库版本、设备系统及 `show` 和 `hide` 的调用位置。最小复现或一段正式构建录屏有助于区分弹窗残留和 Android 系统启动屏。欢迎提交 Pull Request。

---

[原作者的启动白屏教程](https://github.com/crazycodeboy/RNStudyNotes/blob/master/React%20Native%20%E9%97%AE%E9%A2%98%E5%8F%8A%E8%A7%A3%E5%86%B3%E6%96%B9%E6%A1%88%E5%90%88%E9%9B%86/React%20Native%20%E5%90%AF%E5%8A%A8%E7%99%BD%E5%B1%8F%E9%97%AE%E9%A2%98%E8%A7%A3%E5%86%B3%E6%95%99%E7%A8%8B/React%20Native%20%E5%90%AF%E5%8A%A8%E7%99%BD%E5%B1%8F%E9%97%AE%E9%A2%98%E8%A7%A3%E5%86%B3%E6%95%99%E7%A8%8B.md) · [Flutter 启动屏](https://github.com/crazycodeboy/flutter_splash_screen) · [MIT 许可证](https://github.com/crazycodeboy/react-native-splash-screen/blob/master/LICENSE)
