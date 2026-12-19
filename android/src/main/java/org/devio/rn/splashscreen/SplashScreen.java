package org.devio.rn.splashscreen;

import android.app.Activity;
import android.app.Application;
import android.app.Dialog;
import android.os.Build;
import android.os.Bundle;
import android.os.Handler;
import android.os.Looper;
import android.view.WindowManager;

import java.lang.ref.WeakReference;

/**
 * SplashScreen
 * 启动屏
 * from：http://www.devio.org
 * Author:CrazyCodeBoy
 * GitHub:https://github.com/crazycodeboy
 * Email:crazycodeboy@gmail.com
 */
public class SplashScreen {
    // The window keeps its dialog alive while visible. Do not retain a destroyed host.
    // Read and update this reference only on the main thread.
    private static WeakReference<Dialog> mSplashDialog = new WeakReference<Dialog>(null);

    // Android can destroy the host before JS runs. Release the window during
    // onDestroy, while it is still attached, even if isDestroyed() is true.
    private static final Application.ActivityLifecycleCallbacks lifecycle =
            new Application.ActivityLifecycleCallbacks() {
                @Override public void onActivityDestroyed(Activity activity) {
                    Dialog current = mSplashDialog.get();
                    if (current != null && current.getOwnerActivity() == activity) {
                        dismiss(current);
                    }
                }

                @Override public void onActivityCreated(Activity activity, Bundle state) {}
                @Override public void onActivityStarted(Activity activity) {}
                @Override public void onActivityResumed(Activity activity) {}
                @Override public void onActivityPaused(Activity activity) {}
                @Override public void onActivityStopped(Activity activity) {}
                @Override public void onActivitySaveInstanceState(Activity activity, Bundle state) {}
            };

    private static boolean isDestroyed(Activity activity) {
        return Build.VERSION.SDK_INT >= Build.VERSION_CODES.JELLY_BEAN_MR1 && activity.isDestroyed();
    }

    private static void dismiss(Dialog dialog) {
        mSplashDialog.clear();
        dialog.getOwnerActivity().getApplication().unregisterActivityLifecycleCallbacks(lifecycle);
        if (dialog.isShowing()) dialog.dismiss();
    }

    /**
     * 打开启动屏
     */
    public static void show(final Activity activity, final int themeResId, final boolean fullScreen) {
        if (activity == null) return;
        activity.runOnUiThread(new Runnable() {
            @Override
            public void run() {
                if (activity.isFinishing() || isDestroyed(activity)) return;

                Dialog current = mSplashDialog.get();
                if (current != null) {
                    if (current.getOwnerActivity() == activity && current.isShowing()) return;
                    dismiss(current);
                }

                Dialog dialog = new Dialog(activity, themeResId);
                dialog.setOwnerActivity(activity);
                dialog.setContentView(R.layout.launch_screen);
                dialog.setCancelable(false);
                if (fullScreen) {
                    setActivityAndroidP(dialog);
                }
                try {
                    dialog.show();
                } catch (WindowManager.BadTokenException ignored) {
                    // A launch token can expire after the Activity checks above.
                    // Let the app continue without an overlay on this launch.
                    return;
                }
                mSplashDialog = new WeakReference<Dialog>(dialog);
                activity.getApplication().registerActivityLifecycleCallbacks(lifecycle);
            }
        });
    }

    /**
     * 打开启动屏
     */
    public static void show(final Activity activity, final boolean fullScreen) {
        int resourceId = fullScreen ? R.style.SplashScreen_Fullscreen : R.style.SplashScreen_SplashTheme;

        show(activity, resourceId, fullScreen);
    }

    /**
     * 打开启动屏
     */
    public static void show(final Activity activity) {
        show(activity, false);
    }

    /**
     * 关闭启动屏
     */
    public static void hide(final Activity activity) {
        Runnable hideSplash = new Runnable() {
            @Override
            public void run() {
                Dialog current = mSplashDialog.get();
                if (current == null) return;
                // A late callback from a previous Activity must not close its successor.
                if (activity != null && current.getOwnerActivity() != activity) return;
                dismiss(current);
            }
        };
        if (Looper.myLooper() == Looper.getMainLooper()) {
            hideSplash.run();
        } else {
            new Handler(Looper.getMainLooper()).post(hideSplash);
        }
    }

    private static void setActivityAndroidP(Dialog dialog) {
        //设置全屏展示
        if (Build.VERSION.SDK_INT >= 28) {
            if (dialog != null && dialog.getWindow() != null) {
                dialog.getWindow().addFlags(WindowManager.LayoutParams.FLAG_LAYOUT_NO_LIMITS);//全屏显示
                WindowManager.LayoutParams lp = dialog.getWindow().getAttributes();
                lp.layoutInDisplayCutoutMode = WindowManager.LayoutParams.LAYOUT_IN_DISPLAY_CUTOUT_MODE_SHORT_EDGES;
                dialog.getWindow().setAttributes(lp);
            }
        }
    }
}
