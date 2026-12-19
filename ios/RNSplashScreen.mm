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
#import <objc/runtime.h>

// The host owns this presentation. A detached window must be able to deallocate
// even if the JavaScript bundle never finishes loading.
@interface RNSSPresentation : NSObject
@property (nonatomic, copy) NSString *resource;
@property (nonatomic, strong) UIView *view;
@property (nonatomic, strong) UIViewController *controller;
@property (nonatomic) BOOL dismissing;
@end

@implementation RNSSPresentation
@end

#if RCT_NEW_ARCH_ENABLED
#import <rnsplashscreen/rnsplashscreen.h>

// Keep the public header usable from Objective-C and Swift.
@interface RNSplashScreen () <NativeSplashScreenSpec>
@end
#endif

static bool waiting = true;
static const NSTimeInterval legacyWaitLimit = 2.0;
static char presentationKey;
static __weak UIView *currentHost;
static NSString *redisplayResource;

static RNSSPresentation *presentation(UIView *host) {
    return host ? objc_getAssociatedObject(host, &presentationKey) : nil;
}

static void removePresentation(UIView *host, RNSSPresentation *overlay) {
    if (!overlay || presentation(host) != overlay) return;
    [overlay.view removeFromSuperview];
    objc_setAssociatedObject(host, &presentationKey, nil, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
}

static UIWindow *hostWindow(UIView *host) {
    return [host isKindOfClass:[UIWindow class]] ? (UIWindow *)host : host.window;
}

@implementation RNSplashScreen
- (dispatch_queue_t)methodQueue {
    return dispatch_get_main_queue();
}
RCT_EXPORT_MODULE(SplashScreen)

#if RCT_NEW_ARCH_ENABLED
- (std::shared_ptr<facebook::react::TurboModule>)getTurboModule:(const facebook::react::ObjCTurboModule::InitParams &)params {
    return std::make_shared<facebook::react::NativeSplashScreenSpecJSI>(params);
}
#endif

+ (void)observeLoadErrors {
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        NSNotificationCenter *center = [NSNotificationCenter defaultCenter];
        [center addObserver:self selector:@selector(jsLoadError:) name:RCTJavaScriptDidFailToLoadNotification object:nil];
        if (@available(iOS 13.0, *)) {
            [center addObserver:self selector:@selector(sceneDisconnected:) name:UISceneDidDisconnectNotification object:nil];
        }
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

+ (RNSSPresentation *)loadPresentation:(NSString *)name {
    NSBundle *bundle = [NSBundle mainBundle];
    RNSSPresentation *overlay = [RNSSPresentation new];
    overlay.resource = name;
    // Keep the legacy resource choice if both names exist.
    if ([bundle pathForResource:name ofType:@"nib"]) {
        id view = [bundle loadNibNamed:name owner:self options:nil].firstObject;
        if ([view isKindOfClass:[UIView class]]) overlay.view = view;
    } else if ([bundle pathForResource:name ofType:@"storyboardc"]) {
        UIStoryboard *storyboard = [UIStoryboard storyboardWithName:name bundle:bundle];
        overlay.controller = [storyboard instantiateInitialViewController];
        overlay.view = overlay.controller.view;
    }
    return overlay.view ? overlay : nil;
}

+ (void)showSplash:(NSString *)name inRootView:(UIView *)host {
    [self showSplash:name inRootView:host allowRedisplay:NO];
}

+ (void)showSplash:(NSString *)name inRootView:(UIView *)host allowRedisplay:(BOOL)allowRedisplay {
    if (![NSThread isMainThread]) {
        dispatch_async(dispatch_get_main_queue(), ^{
            [self showSplash:name inRootView:host allowRedisplay:allowRedisplay];
        });
        return;
    }
    [self observeLoadErrors];
    waiting = false;
    if (!host) return;

    UIView *previous = currentHost;
    RNSSPresentation *overlay = presentation(previous);
    if (previous != host || overlay.dismissing || ![overlay.resource isEqualToString:name]) {
        removePresentation(previous, overlay);
        overlay = nil;
    }
    currentHost = host;
    redisplayResource = nil;
    if (!overlay) {
        if (!name.length) return;
        overlay = [self loadPresentation:name];
        if (!overlay) return;
        objc_setAssociatedObject(host, &presentationKey, overlay, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    }
    if (allowRedisplay) redisplayResource = overlay.resource;
    overlay.view.frame = host.bounds;
    overlay.view.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    [host addSubview:overlay.view];
}

+ (void)hide {
    if (![NSThread isMainThread]) {
        dispatch_async(dispatch_get_main_queue(), ^{
            [self hide];
        });
        return;
    }
    waiting = false;
    __weak UIView *host = currentHost;
    RNSSPresentation *overlay = presentation(host);
    if (!overlay || overlay.dismissing) return;
    overlay.dismissing = YES;
    // A new show can replace the overlay before this legacy delay expires.
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.1 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        removePresentation(host, overlay);
    });
}

+ (void)resetPresentation {
    UIView *host = currentHost;
    redisplayResource = nil;
    currentHost = nil;
    removePresentation(host, presentation(host));
}

+ (void)sceneDisconnected:(NSNotification *)notification API_AVAILABLE(ios(13.0)) {
    if (hostWindow(currentHost).windowScene == notification.object) [self resetPresentation];
}

+ (void)jsLoadError:(NSNotification *)notification {
    if (![NSThread isMainThread]) {
        dispatch_async(dispatch_get_main_queue(), ^{
            [self jsLoadError:notification];
        });
        return;
    }
    waiting = false;
    [self resetPresentation];
}

RCT_EXPORT_METHOD(hide) {
    [RNSplashScreen hide];
}

RCT_EXPORT_METHOD(show) {
    if (![NSThread isMainThread]) {
        dispatch_async(dispatch_get_main_queue(), ^{
            [self show];
        });
        return;
    }
    UIView *host = currentHost;
    NSString *name = redisplayResource;
    if (!host || !name) return;
    UIWindow *window = hostWindow(host);
    if (!window.isKeyWindow || window.hidden) return;
    if (@available(iOS 13.0, *)) {
        if (window.windowScene && window.windowScene.activationState != UISceneActivationStateForegroundActive) return;
    }
    for (UIView *view = host; view; view = view.superview) {
        if (view.hidden || view.alpha == 0) return;
    }
    [RNSplashScreen showSplash:name inRootView:host allowRedisplay:YES];
}

@end
