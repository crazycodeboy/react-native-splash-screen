// This file is compiled only into the disposable simulator app.
#import "RNSplashScreen.h"

@interface RNSplashScreen (TestBridge)
- (void)show;
+ (void)jsLoadError:(NSNotification *)notification;
+ (void)sceneDisconnected:(NSNotification *)notification API_AVAILABLE(ios(13.0));
@end

static void check(BOOL condition, NSString *message) {
    if (!condition) {
        NSLog(@"Splash regression: %@", message);
        abort();
    }
}

void RNSSCheckOverlays(UIWindow *window, void (^completion)(void)) {
    check(window.isKeyWindow, @"test needs a foreground host");
    RNSplashScreen *bridge = [RNSplashScreen new];
    UIView *first = [[UIView alloc] initWithFrame:window.bounds];
    [window addSubview:first];
    [RNSplashScreen showSplash:@"Dual" inRootView:first];
    UIView *xib = first.subviews.lastObject;
    check(xib && xib.nextResponder == first, @"same-name XIB must win");
    [RNSplashScreen showSplash:@"Repeat" inRootView:first allowRedisplay:YES];
    UIView *story = first.subviews.lastObject;
    check(!xib.superview && story && first.subviews.count == 1, @"replace resource on same host");
    check([story.nextResponder isKindOfClass:[UIViewController class]], @"retain storyboard controller");
    [RNSplashScreen showSplash:@"Repeat" inRootView:first allowRedisplay:YES];
    check(first.subviews.count == 1 && first.subviews.lastObject == story, @"native show must be idempotent");

    UIView *second = [[UIView alloc] initWithFrame:CGRectMake(7, 9, 200, 300)];
    [window addSubview:second];
    [RNSplashScreen showSplash:@"Repeat" inRootView:second allowRedisplay:YES];
    check(first.subviews.count == 0 && second.subviews.count == 1, @"move to a new host");
    [first removeFromSuperview];
    [RNSplashScreen hide];
    [RNSplashScreen hide];
    [bridge show];
    UIView *replacement = second.subviews.lastObject;
    check(replacement && CGRectEqualToRect(replacement.frame, second.bounds), @"use host bounds");

    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 300 * NSEC_PER_MSEC), dispatch_get_main_queue(), ^{
        check(second.subviews.count == 1 && replacement.superview == second, @"late hide removed replacement");
        [RNSplashScreen jsLoadError:nil];
        [bridge show];
        check(second.subviews.count == 0, @"load error must dismiss and revoke redisplay");
        if (window.windowScene) {
            [RNSplashScreen showSplash:@"Repeat" inRootView:second allowRedisplay:YES];
            // Call the handler without disconnecting the simulator's real scene.
            [RNSplashScreen sceneDisconnected:[NSNotification notificationWithName:UISceneDidDisconnectNotification
                                                                            object:window.windowScene]];
            [bridge show];
            check(second.subviews.count == 0, @"disconnected scene retained the overlay");
        }
        [RNSplashScreen showSplash:@"Repeat" inRootView:second allowRedisplay:YES];
        [RNSplashScreen showSplash:@"NotInBundle" inRootView:second allowRedisplay:YES];
        [bridge show];
        check(second.subviews.count == 0, @"missing resource must not restore old content");
        [RNSplashScreen showSplash:@"LaunchScreen" inRootView:second];
        [RNSplashScreen hide];
        [bridge show];
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 300 * NSEC_PER_MSEC), dispatch_get_main_queue(), ^{
            check(second.subviews.count == 0, @"default call must not enable JS redisplay");
            [RNSplashScreen showSplash:@"Repeat" inRootView:second allowRedisplay:YES];
            [RNSplashScreen hide];
            second.hidden = YES;
            [bridge show];
            dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 300 * NSEC_PER_MSEC), dispatch_get_main_queue(), ^{
                check(second.subviews.count == 0, @"hidden host must not redisplay");
                [second removeFromSuperview];
                second.hidden = NO;
                [bridge show];
                check(second.subviews.count == 0, @"detached host must not redisplay");
                __weak UIView *released;
                @autoreleasepool {
                    UIView *temporary = [UIView new];
                    [RNSplashScreen showSplash:@"Repeat" inRootView:temporary allowRedisplay:YES];
                    released = temporary;
                }
                dispatch_async(dispatch_get_main_queue(), ^{
                    check(released == nil, @"discarded host still retained");
                    [bridge show];
                    completion();
                });
            });
        });
    });
}
