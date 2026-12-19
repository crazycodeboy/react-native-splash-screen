/**
 * SplashScreen
 * 启动屏
 * from：http://www.devio.org
 * Author:CrazyCodeBoy
 * GitHub:https://github.com/crazycodeboy
 * Email:crazycodeboy@gmail.com
 */

#import "RNSplashScreen.h"
#import <React/RCTBridge.h>

static bool waiting = true;
static const NSTimeInterval legacyWaitLimit = 2.0;
static UIView* loadingView = nil;
static UIViewController *loadingController = nil;
static __weak UIView *redisplayHost = nil;
static NSString *redisplayResource = nil;

@implementation RNSplashScreen
- (dispatch_queue_t)methodQueue{
    return dispatch_get_main_queue();
}
RCT_EXPORT_MODULE(SplashScreen)

+ (void)observeLoadErrors {
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(jsLoadError:) name:RCTJavaScriptDidFailToLoadNotification object:nil];
    });
}

+ (void)show {
    [self observeLoadErrors];
    // Legacy callers wait inside the launch delegate. If JS never starts,
    // return control to UIKit instead of running this loop indefinitely.
    NSDate *deadline = [NSDate dateWithTimeIntervalSinceNow:legacyWaitLimit];
    while (waiting && deadline.timeIntervalSinceNow > 0) {
        [[NSRunLoop mainRunLoop] runUntilDate:[NSDate dateWithTimeIntervalSinceNow:0.05]];
    }
    waiting = false;
}

+ (void)showSplash:(NSString*)splashScreen inRootView:(UIView*)rootView {
    [self showSplash:splashScreen inRootView:rootView allowRedisplay:NO];
}

+ (void)showSplash:(NSString*)splashScreen inRootView:(UIView*)rootView allowRedisplay:(BOOL)allowRedisplay {
    if (![NSThread isMainThread]) {
        dispatch_async(dispatch_get_main_queue(), ^{
            [self showSplash:splashScreen inRootView:rootView allowRedisplay:allowRedisplay];
        });
        return;
    }
    [self observeLoadErrors];
    waiting = false;
    if (!rootView || !splashScreen.length) return;
    if (loadingView && loadingView.superview != rootView) [self hide];
    redisplayHost = nil;
    redisplayResource = nil;
    if (!loadingView) {
        NSBundle *bundle = [NSBundle mainBundle];
        // Preserve the existing XIB path when both resources share a name.
        if ([bundle pathForResource:splashScreen ofType:@"nib"]) {
            id view = [bundle loadNibNamed:splashScreen owner:self options:nil].firstObject;
            if ([view isKindOfClass:[UIView class]]) loadingView = view;
        } else if ([bundle pathForResource:splashScreen ofType:@"storyboardc"]) {
            UIStoryboard *storyboard = [UIStoryboard storyboardWithName:splashScreen bundle:bundle];
            loadingController = [storyboard instantiateInitialViewController];
            loadingView = loadingController.view;
        }
        if (!loadingView) {
            loadingController = nil;
            return;
        }
    }
    loadingView.frame = rootView.bounds;
    loadingView.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    [rootView addSubview:loadingView];
    if (allowRedisplay) {
        redisplayHost = rootView;
        redisplayResource = [splashScreen copy];
    }
}

+ (void)hide {
    if (![NSThread isMainThread]) {
        dispatch_async(dispatch_get_main_queue(), ^{
            [self hide];
        });
        return;
    }
    waiting = false;
    UIView *view = loadingView;
    if (view == nil) return;
    UIViewController *controller = loadingController;
    loadingController = nil;
    loadingView = nil;
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.1 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        // Keep this presentation's controller alive until its own view is removed.
        UIView *overlay = controller ? controller.view : view;
        [overlay removeFromSuperview];
    });
}

+ (void) jsLoadError:(NSNotification*)notification
{
    // If there was an error loading javascript, hide the splash screen so it can be shown.  Otherwise the splash screen will remain forever, which is a hassle to debug.
    [RNSplashScreen hide];
}

RCT_EXPORT_METHOD(hide) {
    [RNSplashScreen hide];
}

RCT_EXPORT_METHOD(show) {
    if (!redisplayResource) {
        [RNSplashScreen show];
        return;
    }
    UIView *host = redisplayHost;
    UIWindow *window = [host isKindOfClass:[UIWindow class]] ? (UIWindow *)host : host.window;
    if (loadingView || !window.isKeyWindow || window.hidden || host.hidden) return;
    if (@available(iOS 13.0, *)) {
        if (window.windowScene && window.windowScene.activationState != UISceneActivationStateForegroundActive) return;
    }
    [RNSplashScreen showSplash:redisplayResource inRootView:host allowRedisplay:YES];
}

@end
