#import <UIKit/UIKit.h>
#import <QuartzCore/QuartzCore.h>

@interface SBIconView : UIView
@end

#define PREFS_ID   @"com.yourname.voidglass"
#define PREFS_NOTE "com.yourname.voidglass/prefschanged"

static const NSInteger kDockTag  = 0x564F4944;
static const NSInteger kGrayTag  = 0x56475401;
static const NSInteger kTintTag  = 0x56475402;

static BOOL    gTint       = YES;
static BOOL    gHideLabels = YES;
static BOOL    gGlassDock  = YES;
static CGFloat gHue        = 0.6;
static CGFloat gBright     = 0.65;

static void loadPrefs(void) {
    NSUserDefaults *d = [[NSUserDefaults alloc] initWithSuiteName:PREFS_ID];
    [d registerDefaults:@{
        @"tintEnabled": @YES,
        @"hideLabels":  @YES,
        @"glassDock":   @YES,
        @"hue":         @0.6,
        @"brightness":  @0.65
    }];
    gTint       = [d boolForKey:@"tintEnabled"];
    gHideLabels = [d boolForKey:@"hideLabels"];
    gGlassDock  = [d boolForKey:@"glassDock"];
    gHue        = [d floatForKey:@"hue"];
    gBright     = [d floatForKey:@"brightness"];
}

static id vgValue(id obj, NSString *key) {
    @try { return [obj valueForKey:key]; }
    @catch (__unused NSException *e) { return nil; }
}

// Один слой-оверлей поверх иконки с нужным режимом смешивания.
static void vgOverlay(UIView *host, NSInteger tag, BOOL enabled,
                      UIColor *color, NSString *filter) {
    UIView *ov = [host viewWithTag:tag];
    if (!enabled) { [ov removeFromSuperview]; return; }
    if (!ov) {
        ov = [[UIView alloc] init];
        ov.tag = tag;
        ov.userInteractionEnabled = NO;
        ov.clipsToBounds = YES;
        ov.layer.cornerCurve = kCACornerCurveContinuous;
        ov.layer.compositingFilter = filter;
        [host addSubview:ov];
    }
    ov.frame = host.bounds;
    ov.layer.cornerRadius = host.bounds.size.width * 0.2237;
    ov.backgroundColor = color;
}

%hook SBIconView

- (void)layoutSubviews {
    %orig;

    // Подписи иконок
    UIView *label = vgValue(self, @"labelView");
    if ([label isKindOfClass:[UIView class]]) label.hidden = gHideLabels;

    UIView *iv = vgValue(self, @"iconImageView");
    if (![iv isKindOfClass:[UIView class]]) return;

    Class folderCls = NSClassFromString(@"SBFolderIconView");
    if (folderCls && [self isKindOfClass:folderCls]) {
        // Папка: тонкая стеклянная рамка
        iv.layer.cornerCurve = kCACornerCurveContinuous;
        iv.layer.cornerRadius = iv.bounds.size.width * 0.2237;
        iv.layer.borderWidth = 0.6;
        iv.layer.borderColor = [UIColor colorWithWhite:1.0 alpha:0.35].CGColor;
        return;
    }

    // Тонировка: сначала обесцвечиваем, потом умножаем на цвет
    UIColor *tint = [UIColor colorWithHue:gHue saturation:0.7 brightness:gBright alpha:1.0];
    vgOverlay(iv, kGrayTag, gTint, [UIColor colorWithWhite:0.5 alpha:1.0], @"colorBlendMode");
    vgOverlay(iv, kTintTag, gTint, tint, @"multiplyBlendMode");
}

%end

@interface SBDockView : UIView
@end

%hook SBDockView

- (void)layoutSubviews {
    %orig;

    UIVisualEffectView *glass = (UIVisualEffectView *)[self viewWithTag:kDockTag];
    if (!gGlassDock) { [glass removeFromSuperview]; return; }

    if (!glass) {
        UIBlurEffect *blur = [UIBlurEffect effectWithStyle:UIBlurEffectStyleSystemUltraThinMaterial];
        glass = [[UIVisualEffectView alloc] initWithEffect:blur];
        glass.tag = kDockTag;
        glass.userInteractionEnabled = NO;
        glass.clipsToBounds = YES;
        glass.layer.cornerCurve = kCACornerCurveContinuous;
        glass.layer.cornerRadius = 32;
        glass.layer.borderWidth = 0.5;
        glass.layer.borderColor = [UIColor colorWithWhite:1.0 alpha:0.35].CGColor;
        [self insertSubview:glass atIndex:0];
    }
    glass.frame = CGRectInset(self.bounds, 12, 4);
}

%end

static void prefsChanged(CFNotificationCenterRef c, void *o, CFStringRef n,
                         const void *obj, CFDictionaryRef u) {
    loadPrefs();
}

%ctor {
    loadPrefs();
    CFNotificationCenterAddObserver(CFNotificationCenterGetDarwinNotifyCenter(),
        NULL, prefsChanged, CFSTR(PREFS_NOTE), NULL,
        CFNotificationSuspensionBehaviorCoalesce);
}
