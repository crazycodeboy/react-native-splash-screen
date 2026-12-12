package org.devio.rn.splashscreen;

import android.app.Activity;
import android.app.Dialog;

import org.junit.After;
import org.junit.Before;
import org.junit.Test;
import org.junit.runner.RunWith;
import org.robolectric.Robolectric;
import org.robolectric.RobolectricTestRunner;
import org.robolectric.android.controller.ActivityController;
import org.robolectric.annotation.Config;
import org.robolectric.shadows.ShadowDialog;
import org.robolectric.shadows.ShadowLooper;

import static org.junit.Assert.assertFalse;
import static org.junit.Assert.assertNotSame;
import static org.junit.Assert.assertSame;
import static org.junit.Assert.assertTrue;

@RunWith(RobolectricTestRunner.class)
@Config(manifest = Config.NONE, sdk = {28, 35})
public class SplashScreenTest {
    private ActivityController<Activity> host;
    private Activity activity;

    @Before
    public void setUp() {
        host = Robolectric.buildActivity(Activity.class).setup();
        activity = host.get();
    }

    @After
    public void tearDown() {
        SplashScreen.hide(null);
        for (Dialog dialog : ShadowDialog.getShownDialogs()) {
            if (dialog.isShowing()) dialog.dismiss();
        }
        if (!activity.isDestroyed()) host.close();
    }

    @Test
    public void repeatedShowNeedsOnlyOneHide() {
        SplashScreen.show(activity);
        Dialog first = ShadowDialog.getLatestDialog();
        assertTrue(first.isShowing());
        SplashScreen.show(activity);
        Dialog last = ShadowDialog.getLatestDialog();
        SplashScreen.hide(activity);
        assertFalse("The first window must close", first.isShowing());
        assertFalse(last.isShowing());
        assertSame("A duplicate call must not create another window", first, last);
    }

    @Test
    public void duplicateShowKeepsTheOriginalTheme() {
        SplashScreen.show(activity, R.style.SplashScreen_SplashTheme, false);
        Dialog first = ShadowDialog.getLatestDialog();
        SplashScreen.show(activity, true);
        assertSame(first, ShadowDialog.getLatestDialog());
        SplashScreen.hide(null);
        assertFalse(first.isShowing());
    }

    @Test
    public void anotherLaunchCanShowAfterRepeatedHide() {
        SplashScreen.hide(null);
        SplashScreen.show(activity);
        Dialog first = ShadowDialog.getLatestDialog();
        SplashScreen.hide(activity);
        SplashScreen.hide(activity);
        SplashScreen.show(activity);
        assertFalse(first.isShowing());
        assertNotSame(first, ShadowDialog.getLatestDialog());
        assertTrue(ShadowDialog.getLatestDialog().isShowing());
    }

    @Test
    public void lateHideFromPreviousHostLeavesNewHostVisible() {
        SplashScreen.show(activity);
        Dialog original = ShadowDialog.getLatestDialog();
        try (ActivityController<Activity> next = Robolectric.buildActivity(Activity.class).setup()) {
            SplashScreen.show(next.get());
            Dialog replacement = ShadowDialog.getLatestDialog();
            assertNotSame(original, replacement);
            assertFalse(original.isShowing());
            SplashScreen.hide(activity);
            assertTrue(replacement.isShowing());
            SplashScreen.hide(null);
            assertFalse(replacement.isShowing());
        }
    }

    @Test
    public void finishingOrDestroyedHostCannotReplaceCurrentWindow() {
        try (ActivityController<Activity> next = Robolectric.buildActivity(Activity.class).setup()) {
            SplashScreen.show(next.get());
            Dialog current = ShadowDialog.getLatestDialog();
            activity.finish();
            SplashScreen.show(activity);
            host.close();
            SplashScreen.show(activity);
            assertSame(current, ShadowDialog.getLatestDialog());
            SplashScreen.hide(null);
            assertFalse(current.isShowing());
        }
    }

    @Test
    public void queuedBridgeCallsAreSerializedOnMainThread() throws InterruptedException {
        Thread bridge = new Thread(() -> {
            SplashScreen.show(activity);
            SplashScreen.show(activity);
            SplashScreen.hide(null);
        });
        bridge.start();
        bridge.join();
        ShadowLooper.shadowMainLooper().idle();
        assertFalse(ShadowDialog.getShownDialogs().isEmpty());
        for (Dialog dialog : ShadowDialog.getShownDialogs()) {
            assertFalse(dialog.isShowing());
        }
    }
}
