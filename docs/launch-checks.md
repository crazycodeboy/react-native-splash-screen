# Where does startup stop?

[中文](#中文) · [Tested combinations](../README.md#compatibility) · [Run the example](../examples)

Start with a release build. Record one cold launch and one resume. Note when native startup runs, when the first React screen mounts, when `hide()` runs and whether a tap changes anything. The first missing event usually narrows the search.

| What you see | First check | Evidence to include |
| --- | --- | --- |
| The build stops | Find the **first** failing task. For duplicate classes, a missing namespace or an obsolete ProGuard file, follow the [Android upgrade checks](../README.md#android-build-fails-after-a-react-native-upgrade). | The task, first error and failing module. A warning about a manifest attribute may precede an unrelated failure. |
| The native module is missing or registered twice | Run `npx react-native config` in the app. If autolinking finds the package, check for a second manual registration. On iOS, install Pods and rebuild the native app. | The dependency entry and relevant import. Remove local paths before posting. |
| Two images appear in sequence | On Android 12+, compare the [system launch screen](https://developer.android.com/develop/ui/views/launch/splash-screen/migrate) with the app's layout. Temporarily omit the extra app-owned splash on that OS in a test build. | A cold-start recording and the launch theme. |
| The home screen renders but taps fail | Log each native and JS show call. Keep one native call and hide when the first usable screen mounts. See [the repeated-show regression](android-startup.md). | The order of calls and whether a tap works after recreating the Activity. |
| Android exits or reports a leaked window | Find the earliest exception before `WindowLeaked`. Distinguish failure to attach a dialog from failure during cleanup. | The first application frames and the exact Back, Home or relaunch sequence. |
| An input displays launch artwork or Android reports a drawable error | Check whether `android:editTextBackground` points at `@layout/launch_screen`. Restore the normal input background. Keep the splash in [its own layout](../examples/launch_screen.xml). | The resource type, file and theme entry. |
| The iOS launch delegate never returns | Check if JS can start before a legacy `[RNSplashScreen show]` call waits for it. With the [XIB setup](../README.md#swift-setup), start React, attach the overlay to the window and let the delegate return. | The delegate class, startup call and whether the first screen mounted. |
| A notification or link opens the wrong screen | Compare a cold launch from the icon, a cold launch from the link and a warm link. Log when the app receives the event and when navigation becomes ready. | Event order only. Omit URLs, notification payloads and account details. |

## A short control test

Use the [example app](../examples). Tap **Taps 0** and check that it changes to **Taps 1**. Background the app, resume it and tap again. If your app depends on a remote request, try the same sequence offline. Mount a loading or retry screen so a failed request can still reach `hide()`.

If the example works and your app fails, compare the native entry point, launch resources and first React screen one at a time. Record the smallest change that brings the failure back.

## 中文

用正式构建分别测试一次冷启动和一次后台恢复。依次记下原生启动、React 首屏挂载、调用 `hide()` 和第一次点击的时间。优先排查第一个没有发生的步骤。

| 现象 | 先检查什么 | 反馈时附上什么 |
| --- | --- | --- |
| 构建中断 | 找到最先失败的任务。重复依赖、缺少 namespace 和旧版 ProGuard 文件可参考[升级说明](../README.zh.md)。 | 失败模块、任务和第一条错误。Manifest 警告后面可能还有其他错误。 |
| 原生模块缺失或重复注册 | 在应用目录运行 `npx react-native config`。自动链接已识别时检查是否又手动注册。iOS 重新安装 Pods 后构建原生应用。 | 依赖条目和导入代码，移除本地路径。 |
| 连续出现两张启动画面 | Android 12 及以上先区分[系统启动画面](https://developer.android.com/develop/ui/views/launch/splash-screen/migrate)和应用布局。在测试构建里暂时跳过额外的启动弹窗做对照。 | 冷启动录屏和启动主题。 |
| 首屏已显示却点不动 | 记录原生和 JS 分别调用了几次 show。保留一次原生调用，首个可用页面挂载后隐藏。参见[重复弹窗复盘](android-startup.md#中文)。 | 调用次序，以及重建 Activity 后能否点击。 |
| Android 闪退或提示窗口泄漏 | 查看 `WindowLeaked` 前面是否有更早的异常，区分创建窗口失败和退出时清理失败。 | 应用相关的首段堆栈和返回、切后台、重新打开的操作顺序。 |
| 输入框出现启动图或资源加载失败 | 检查 `android:editTextBackground` 是否引用了 `@layout/launch_screen`。恢复输入框原有背景，启动页使用[独立布局](../examples/launch_screen.xml)。 | 资源类型、文件名和主题配置。 |
| iOS 启动回调无法返回 | 检查旧的 `[RNSplashScreen show]` 是否在 React 启动前就开始等待。使用 [XIB 方式](../README.zh.md#swift-接入)时，先启动 React，再把视图添加到窗口，让代理方法返回。 | 代理类名、调用位置和首屏是否挂载。 |
| 通知或深链接打开了错误页面 | 分别从图标冷启动、从链接冷启动和从后台打开链接。记录应用收到事件和导航就绪的时间。 | 仅提供事件顺序，移除完整链接、通知载荷和账号信息。 |

### 最小对照

运行[示例应用](../examples)，点击 **Taps 0** 后应显示 **Taps 1**。切到后台再回来，确认仍能点击。首屏依赖网络时再测一次断网，确保请求失败后也能挂载重试页并执行 `hide()`。如果只有自己的应用失败，逐一替换原生入口、启动资源和 React 首屏，找出重新触发问题的最小改动。
