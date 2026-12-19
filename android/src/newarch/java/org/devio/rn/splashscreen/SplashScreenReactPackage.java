package org.devio.rn.splashscreen;

import com.facebook.react.BaseReactPackage;
import com.facebook.react.bridge.NativeModule;
import com.facebook.react.bridge.ReactApplicationContext;
import com.facebook.react.module.model.ReactModuleInfo;
import com.facebook.react.module.model.ReactModuleInfoProvider;
import java.util.Collections;

public class SplashScreenReactPackage extends BaseReactPackage {
    @Override
    public NativeModule getModule(String name, ReactApplicationContext context) {
        return SplashScreenModule.NAME.equals(name) ? new SplashScreenModule(context) : null;
    }

    @Override
    public ReactModuleInfoProvider getReactModuleInfoProvider() {
        String name = SplashScreenModule.NAME;
        return () -> Collections.singletonMap(name, new ReactModuleInfo(
                name, SplashScreenModule.class.getName(), false, false, false, true));
    }
}
