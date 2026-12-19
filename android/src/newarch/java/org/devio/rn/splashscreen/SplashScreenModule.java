package org.devio.rn.splashscreen;

import com.facebook.react.bridge.ReactApplicationContext;
import com.facebook.react.bridge.ReactMethod;
import com.facebook.react.module.annotations.ReactModule;

/**
 * SplashScreen
 * 启动屏
 * from：http://www.devio.org
 * Author:CrazyCodeBoy
 * GitHub:https://github.com/crazycodeboy
 * Email:crazycodeboy@gmail.com
 */

@ReactModule(name = SplashScreenModule.NAME)
public class SplashScreenModule extends NativeSplashScreenSpec {
    public SplashScreenModule(ReactApplicationContext reactContext) {
        super(reactContext);
    }

    /**
     * 打开启动屏
     */
    @Override
    @ReactMethod
    public void show() {
        SplashScreen.show(getReactApplicationContext().getCurrentActivity());
    }

    /**
     * 关闭启动屏
     */
    @Override
    @ReactMethod
    public void hide() {
        SplashScreen.hide(getReactApplicationContext().getCurrentActivity());
    }
}
