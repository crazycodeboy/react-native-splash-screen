# The home screen rendered. Why did taps go nowhere?

[中文](#中文) · [Upgrade to 3.3.1](https://github.com/crazycodeboy/react-native-splash-screen/releases/tag/v3.3.1) · [Report #623](https://github.com/crazycodeboy/react-native-splash-screen/issues/623)

A log showed that `hide()` ran. React had already rendered the home screen. But an Android dialog was still intercepting every tap. The useful question was **how many windows did we open?**

| Step on the same Activity | 3.3.0 | 3.3.1 |
| --- | --- | --- |
| Native startup calls `show()` | Dialog A opens | Dialog A opens |
| JavaScript calls `show()` again | Dialog B covers A. The library now tracks B. | A stays visible with the original theme. |
| JavaScript calls `hide()` once | B closes. A still blocks input. | A closes. Taps reach the home screen. |

A longer timer only delays the last row. On 3.3.0, remove the extra JS call and keep the native one. On either version, hide once the first usable screen is ready, including an error screen if startup fails.

## Try it on a release build

1. Use the [Android test app](../tests/android-release). Its second `show()` is deliberate. Keep that call out of normal app code.
2. Start the app cold. Once the dialog appears, the [test driver](../tests/android-release/smoke.py) sends a link that triggers one `hide()`.
3. Tap the home button **inside the app**. The counter must change from 0 to 1. Background and resume the app, check that the count survives, then recreate the Activity and repeat.

[See the passing emulator run](https://github.com/crazycodeboy/react-native-splash-screen/actions/runs/48994212208/job/150695474879) on React Native 0.75.4, Hermes, legacy architecture, Android 15. If two images appear **in sequence** and the app responds, check the [Android 12 system splash](https://developer.android.com/develop/ui/views/launch/splash-screen/migrate).

## If the build fails before launch

For [duplicate classes](https://github.com/crazycodeboy/react-native-splash-screen/issues/652), run this from the app’s `android/` directory. On Windows use `.\gradlew.bat`.

```sh
./gradlew :app:dependencyInsight --configuration releaseRuntimeClasspath --dependency support-compat
```

In 3.3.0 one path was `react-native-splash-screen → appcompat-v7 → support-compat`. Thanks to [umeshdangrecha](https://github.com/crazycodeboy/react-native-splash-screen/pull/650) and [HtSpChakradharCholleti](https://github.com/crazycodeboy/react-native-splash-screen/pull/670) for exploring removal and AndroidX migration. The [released fix](https://github.com/crazycodeboy/react-native-splash-screen/pull/678) keeps AppCompat themes and selects the dependency using the host’s AndroidX flag. Check any remaining paths individually.

## 中文

### 首页渲染了，为什么点不动？

日志里有 `hide()`，React 也渲染了首页，用户的点击却一直被 Android 弹窗拦住。排查这个问题，先数一数同一个 Activity 打开了几个弹窗。

| 调用顺序 | 3.3.0 | 3.3.1 |
| --- | --- | --- |
| 原生启动时调用 `show()` | 打开 A | 打开 A |
| JS 再调用一次 `show()` | B 盖住 A，库只记住了 B | 继续使用 A，保留原主题 |
| JS 调用一次 `hide()` | B 消失，A 还在拦截点击 | A 消失，首页能收到点击 |

延迟两秒只是把最后一步往后推。还在使用 3.3.0 时，保留原生调用，去掉 JS 里的第二次 `show()`。启动失败时也要在错误页准备好后关闭启动屏。

**验证时，请真的点一下首页。** [测试应用](../tests/android-release)故意调用两次 `show()`，看到启动屏后通过链接触发一次 `hide()`。点击首页，计数应从 0 变为 1。切到后台再返回，计数仍应为 1。重建 Activity 后再测一遍。[这次实测](https://github.com/crazycodeboy/react-native-splash-screen/actions/runs/48994212208/job/150695474879)使用 RN 0.75.4、Hermes、旧架构和 Android 15 模拟器。

若 Android 12 及以上设备先后显示两张启动图，最后能正常操作，请检查[系统启动屏](https://developer.android.com/develop/ui/views/launch/splash-screen/migrate)。若构建阶段就报重复类，请在应用的 `android/` 目录运行[上方的依赖追踪命令](#if-the-build-fails-before-launch)，逐条检查谁还在引入 `support-compat`。

[Follow @crazycodeboy for React Native upgrade notes](https://github.com/crazycodeboy) · [收藏项目和回归用例](https://github.com/crazycodeboy/react-native-splash-screen)
