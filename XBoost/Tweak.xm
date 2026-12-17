#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>
#import <QuartzCore/QuartzCore.h>
#import <rootless.h>

static NSString * const kXBoostDomain = @"com.iqbal.xboost";
static CFStringRef const kXBoostReloadNotification = CFSTR("com.iqbal.xboost/ReloadPrefs");

static BOOL gEnabled = YES;
static BOOL gFastAnimations = YES;
static double gAnimSpeed = 0.40;
static BOOL gReduceBlur = YES;
static BOOL gReduceMotion = NO;
static BOOL gDisableParallax = YES;

static __thread int tAnimDepth = 0;

static NSDictionary *readXBoostPlist(void) {
    NSArray<NSString *> *paths = @[
        ROOT_PATH_NS(@"/var/mobile/Library/Preferences/com.iqbal.xboost.plist"),
        @"/var/mobile/Library/Preferences/com.iqbal.xboost.plist"
    ];
    for (NSString *path in paths) {
        NSDictionary *dict = [NSDictionary dictionaryWithContentsOfFile:path];
        if (dict) {
            return dict;
        }
    }
    return nil;
}

static BOOL prefBool(NSDictionary *dict, NSUserDefaults *defaults, NSString *key, BOOL fallback) {
    id val = dict[key];
    if (!val) {
        val = [defaults objectForKey:key];
    }
    return val ? [val boolValue] : fallback;
}

static double prefDouble(NSDictionary *dict, NSUserDefaults *defaults, NSString *key, double fallback) {
    id val = dict[key];
    if (!val) {
        val = [defaults objectForKey:key];
    }
    return val ? [val doubleValue] : fallback;
}

static void loadPreferences(void) {
    CFPreferencesAppSynchronize((__bridge CFStringRef)kXBoostDomain);
    NSUserDefaults *defaults = [[NSUserDefaults alloc] initWithSuiteName:kXBoostDomain];
    NSDictionary *plist = readXBoostPlist();

    gEnabled = prefBool(plist, defaults, @"enabled", YES);
    gFastAnimations = prefBool(plist, defaults, @"fastAnimations", YES);
    gAnimSpeed = prefDouble(plist, defaults, @"animSpeed", 0.40);
    if (gAnimSpeed < 0.15) gAnimSpeed = 0.15;
    if (gAnimSpeed > 1.0) gAnimSpeed = 1.0;

    gReduceBlur = prefBool(plist, defaults, @"reduceBlur", YES);
    gReduceMotion = prefBool(plist, defaults, @"reduceMotion", NO);
    gDisableParallax = prefBool(plist, defaults, @"disableParallax", YES);
}

static void prefsChangedCallback(CFNotificationCenterRef center, void *observer, CFStringRef name, const void *object, CFDictionaryRef userInfo) {
    loadPreferences();
}

static inline NSTimeInterval scaledDuration(NSTimeInterval duration) {
    if (!gEnabled || !gFastAnimations) return duration;
    // Skip instant layout passes and long timers/animations (> 1.5s)
    if (duration <= 0.05 || duration > 1.5) return duration;
    NSTimeInterval scaled = duration * gAnimSpeed;
    return scaled < 0.04 ? 0.04 : scaled;
}

static inline NSTimeInterval scaledDelay(NSTimeInterval delay) {
    if (!gEnabled || !gFastAnimations) return delay;
    if (delay <= 0.01 || delay > 0.5) return delay;
    return delay * gAnimSpeed;
}

// MARK: - SpringBoard Fluid Spring Physics (iOS 15/16 App Open/Close, Switcher, Folders, CC)

%hook SBFFluidBehaviorSettings

- (double)response {
    double orig = %orig;
    if (gEnabled && gFastAnimations && orig > 0.05) {
        double scaled = orig * gAnimSpeed;
        return scaled < 0.06 ? 0.06 : scaled;
    }
    return orig;
}

- (double)trackingResponse {
    double orig = %orig;
    if (gEnabled && gFastAnimations && orig > 0.02) {
        double scaled = orig * gAnimSpeed;
        return scaled < 0.015 ? 0.015 : scaled;
    }
    return orig;
}

%end

// MARK: - UIView Animation Speedup (guarded against nested double-scaling)

%hook UIView

+ (void)animateWithDuration:(NSTimeInterval)duration animations:(void (^)(void))animations {
    if (tAnimDepth == 0 && gEnabled && gFastAnimations) {
        tAnimDepth++;
        %orig(scaledDuration(duration), animations);
        tAnimDepth--;
        return;
    }
    %orig;
}

+ (void)animateWithDuration:(NSTimeInterval)duration animations:(void (^)(void))animations completion:(void (^)(BOOL finished))completion {
    if (tAnimDepth == 0 && gEnabled && gFastAnimations) {
        tAnimDepth++;
        %orig(scaledDuration(duration), animations, completion);
        tAnimDepth--;
        return;
    }
    %orig;
}

+ (void)animateWithDuration:(NSTimeInterval)duration delay:(NSTimeInterval)delay options:(UIViewAnimationOptions)options animations:(void (^)(void))animations completion:(void (^)(BOOL finished))completion {
    if (tAnimDepth == 0 && gEnabled && gFastAnimations) {
        tAnimDepth++;
        %orig(scaledDuration(duration), scaledDelay(delay), options, animations, completion);
        tAnimDepth--;
        return;
    }
    %orig;
}

+ (void)animateWithDuration:(NSTimeInterval)duration delay:(NSTimeInterval)delay usingSpringWithDamping:(CGFloat)dampingRatio initialSpringVelocity:(CGFloat)velocity options:(UIViewAnimationOptions)options animations:(void (^)(void))animations completion:(void (^)(BOOL finished))completion {
    if (tAnimDepth == 0 && gEnabled && gFastAnimations) {
        tAnimDepth++;
        %orig(scaledDuration(duration), scaledDelay(delay), dampingRatio, velocity, options, animations, completion);
        tAnimDepth--;
        return;
    }
    %orig;
}

// Disable Home/Lock Screen parallax tilt motion effects to save GPU compositing
- (void)addMotionEffect:(UIMotionEffect *)effect {
    if (gEnabled && gDisableParallax) {
        return;
    }
    %orig;
}

%end

// MARK: - GPU Blur & Motion Relief (Native UIKit Accessibility Hooks in SpringBoard Only)

%hookf(BOOL, UIAccessibilityIsReduceTransparencyEnabled) {
    if (gEnabled && gReduceBlur) {
        return YES;
    }
    return %orig();
}

%hookf(BOOL, UIAccessibilityIsReduceMotionEnabled) {
    if (gEnabled && gReduceMotion) {
        return YES;
    }
    return %orig();
}

// Downscale any remaining live CABackdropLayer render targets to ease A11 GPU fillrate
%hook CABackdropLayer

- (void)setScale:(double)scale {
    if (gEnabled && gReduceBlur && scale > 0.25) {
        %orig(0.25);
        return;
    }
    %orig;
}

%end

%ctor {
    @autoreleasepool {
        loadPreferences();
        CFNotificationCenterAddObserver(
            CFNotificationCenterGetDarwinNotifyCenter(),
            NULL,
            prefsChangedCallback,
            kXBoostReloadNotification,
            NULL,
            CFNotificationSuspensionBehaviorDeliverImmediately
        );
    }
}
