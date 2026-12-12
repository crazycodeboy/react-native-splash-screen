package org.devio.rn.splashscreen;

// Use framework resources to isolate window ownership from the host app's branding.
final class R {
    static final class layout {
        static final int launch_screen = android.R.layout.simple_list_item_1;
    }

    static final class style {
        static final int SplashScreen_SplashTheme = android.R.style.Theme_Material_Light_NoActionBar;
        static final int SplashScreen_Fullscreen = android.R.style.Theme_Material_Light_NoActionBar_Fullscreen;
    }
}
