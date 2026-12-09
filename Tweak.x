#import <UIKit/UIKit.h>
#import <QuartzCore/QuartzCore.h>
#import <objc/message.h>

@interface SBIconView : UIView
@end
@interface SBDockView : UIView
@end
@interface SBHIconManager : NSObject
@end
@interface SBIconController : UIViewController
@end
@interface SBFolderView : UIView
@end
@interface SBIconListView : UIView
@end
@interface CCUIContentModuleContainerView : UIView
@end
@interface PLPlatterView : UIView
@end
@interface SBFLockScreenDateView : UIView
@end

#define PREFS_ID   @"com.yourname.voidglass"
#define PREFS_NOTE "com.yourname.voidglass/prefschanged"
#define WELCOME_NOTE "com.yourname.voidglass/welcome"
#define VG_VERSION @"0.9.5"

static const NSInteger kDockTag   = 0x564F4944;
static const NSInteger kGrayTag   = 0x56475401;
static const NSInteger kTintTag   = 0x56475402;
static const NSInteger kGlintTag  = 0x56475410;
static const NSInteger kDockShadowTag = 0x564F4945;

static NSInteger gIconStyle = 3;   // 0 красочный, 1 тёмный, 2 прозрачный, 3 тонированный
static NSInteger gIconSize  = 1;   // 0 маленький .. 3 огромный
static NSInteger gBlurLevel = 0;   // 0 лёгкое .. 3 максимум
static BOOL    gVolGlass    = YES;
static BOOL    gLockFont    = NO;
static CGFloat gLockWeight  = 0.3;
static BOOL    gHideLabels  = YES;
static BOOL    gGlassDock   = YES;
static BOOL    gEditPanel   = YES;
static BOOL    gGlint       = YES;
static BOOL    gFolderGlass = YES;
static BOOL    gCCGlass     = YES;
static BOOL    gLockGlass   = YES;
static BOOL    gLockClock   = YES;
static CGFloat gHue         = 0.6;
static CGFloat gBright      = 0.65;
static CGFloat gGlintStr    = 0.7;

static NSInteger gBgMode   = 0;    // 0 системный, 1 градиент, 2 цвет, 3 фото
static NSInteger gBgPreset = 0;
static CGFloat   gBgHue    = 0.6;
static NSData   *gBgPhoto  = nil;
static BOOL      gSearchPill = YES;
static BOOL      gSwipeBlur  = YES;
static CGFloat   gSwipeStr   = 0.7;
static NSInteger gGlintAnim  = 1;     // 0 выкл, 1 мерцание, 2 пульс, 3 дыхание
static CGFloat   gGlassSat   = 1.6;
static BOOL      gGlassTint  = NO;
static BOOL      gGlassShadow = YES;
static NSInteger gLaunchAnim = 1;     // 0 выкл, 1 размытие, 2 волны, 3 свечение
static NSInteger gPageFx     = 0;     // 0 выкл, 1 масштаб, 2 карусель, 3 веер
static BOOL      gPressAnim  = YES;
static BOOL      gRipple     = YES;
static BOOL      gBgAnimated = NO;
static CGFloat   gCorner     = 0.2237;
static CGFloat   gIconAlpha  = 1.0;
static BOOL      gHideDock   = NO;
static NSTimeInterval gTouchDown = 0;

static __weak UIView *gDockView = nil;
static void vgUpdatePill(void);

static void loadPrefs(void) {
    NSUserDefaults *d = [[NSUserDefaults alloc] initWithSuiteName:PREFS_ID];
    [d registerDefaults:@{
        @"iconStyle": @3, @"iconSize": @1, @"blurLevel": @0,
        @"hideLabels": @YES, @"glassDock": @YES,
        @"editPanel": @YES, @"glintEnabled": @YES, @"folderGlass": @YES,
        @"ccGlass": @YES, @"volumeGlass": @YES,
        @"lockGlass": @YES, @"lockClock": @YES, @"lockFont": @NO, @"lockWeight": @0.3,
        @"hue": @0.6, @"brightness": @0.65, @"glintStrength": @0.7,
        @"bgMode": @0, @"bgPreset": @0, @"bgHue": @0.6,
        @"searchPill": @YES, @"swipeBlur": @YES, @"swipeBlurStrength": @0.7,
        @"glintAnim": @1, @"glassSat": @1.6, @"glassTint": @NO, @"glassShadow": @YES,
        @"launchAnim": @1, @"pageFx": @0, @"pressAnim": @YES, @"ripple": @YES,
        @"bgAnimated": @NO, @"iconCorner": @0.2237, @"iconAlpha": @1.0, @"hideDock": @NO
    }];
    gIconStyle   = [d integerForKey:@"iconStyle"];
    gIconSize    = [d integerForKey:@"iconSize"];
    gBlurLevel   = [d integerForKey:@"blurLevel"];
    gVolGlass    = [d boolForKey:@"volumeGlass"];
    gLockFont    = [d boolForKey:@"lockFont"];
    gLockWeight  = [d floatForKey:@"lockWeight"];
    gBgMode      = [d integerForKey:@"bgMode"];
    gBgPreset    = [d integerForKey:@"bgPreset"];
    gBgHue       = [d floatForKey:@"bgHue"];
    gBgPhoto     = [d dataForKey:@"bgPhoto"];
    gSearchPill  = [d boolForKey:@"searchPill"];
    gSwipeBlur   = [d boolForKey:@"swipeBlur"];
    gSwipeStr    = [d floatForKey:@"swipeBlurStrength"];
    gGlintAnim   = [d integerForKey:@"glintAnim"];
    gGlassSat    = [d floatForKey:@"glassSat"];
    gGlassTint   = [d boolForKey:@"glassTint"];
    gGlassShadow = [d boolForKey:@"glassShadow"];
    gLaunchAnim  = [d integerForKey:@"launchAnim"];
    gPageFx      = [d integerForKey:@"pageFx"];
    gPressAnim   = [d boolForKey:@"pressAnim"];
    gRipple      = [d boolForKey:@"ripple"];
    gBgAnimated  = [d boolForKey:@"bgAnimated"];
    gCorner      = [d floatForKey:@"iconCorner"];
    gIconAlpha   = [d floatForKey:@"iconAlpha"];
    gHideDock    = [d boolForKey:@"hideDock"];
    gHideLabels  = [d boolForKey:@"hideLabels"];
    gGlassDock   = [d boolForKey:@"glassDock"];
    gEditPanel   = [d boolForKey:@"editPanel"];
    gGlint       = [d boolForKey:@"glintEnabled"];
    gFolderGlass = [d boolForKey:@"folderGlass"];
    gCCGlass     = [d boolForKey:@"ccGlass"];
    gLockGlass   = [d boolForKey:@"lockGlass"];
    gLockClock   = [d boolForKey:@"lockClock"];
    gHue         = [d floatForKey:@"hue"];
    gBright      = [d floatForKey:@"brightness"];
    gGlintStr    = [d floatForKey:@"glintStrength"];
}

static UIBlurEffectStyle vgBlurStyle(void) {
    switch (gBlurLevel) {
        case 1:  return UIBlurEffectStyleSystemThinMaterial;
        case 2:  return UIBlurEffectStyleSystemMaterial;
        case 3:  return UIBlurEffectStyleSystemThickMaterial;
        default: return UIBlurEffectStyleSystemUltraThinMaterial;
    }
}

// Базовый масштаб иконок по настройке «Размер иконок»
static CGFloat vgBaseScale(void) {
    static const CGFloat scales[4] = { 0.85, 1.0, 1.12, 1.22 };
    return scales[MAX(0, MIN(3, gIconSize))];
}

// Стекло с повышенной насыщенностью (приём из приватного _UICustomBlurEffect).
// Если класса нет, берётся обычное размытие. При «Понижении прозрачности» эффекта нет.
static UIVisualEffect *vgGlassEffect(void) {
    if (UIAccessibilityIsReduceTransparencyEnabled()) return nil;
    Class c = NSClassFromString(@"_UICustomBlurEffect");
    if (c && gGlassSat > 1.05) {
        id e = [[c alloc] init];
        static const double radii[4] = { 12, 20, 30, 44 };
        @try {
            [e setValue:@(radii[MAX(0, MIN(3, gBlurLevel))]) forKey:@"blurRadius"];
            [e setValue:@(gGlassSat) forKey:@"saturationDeltaFactor"];
            [e setValue:@1.0 forKey:@"scale"];
            if (gGlassTint) {
                [e setValue:[UIColor colorWithHue:gHue saturation:0.55 brightness:1 alpha:1] forKey:@"colorTint"];
                [e setValue:@0.14 forKey:@"colorTintAlpha"];
            }
            if ([e isKindOfClass:[UIVisualEffect class]]) return (UIVisualEffect *)e;
        } @catch (__unused NSException *ex) {}
    }
    return [UIBlurEffect effectWithStyle:vgBlurStyle()];
}

static id vgValue(id obj, NSString *key) {
    @try { return [obj valueForKey:key]; }
    @catch (__unused NSException *e) { return nil; }
}

// ---------- «Жидкое стекло»: блик + светящаяся кромка ----------

@interface VGGlintView : UIView
@property (nonatomic) CGFloat radius;
@property (nonatomic) CGFloat strength;
@property (nonatomic) BOOL animated;
@end

@implementation VGGlintView {
    CAGradientLayer *_sheen;
    CAGradientLayer *_border;
    CAShapeLayer *_mask;
    CALayer *_bandHost;
    CAGradientLayer *_band;
    CALayer *_pulse;
    NSInteger _appliedStyle;
    CGFloat _appliedW;
}

- (instancetype)initWithFrame:(CGRect)f {
    if ((self = [super initWithFrame:f])) {
        self.userInteractionEnabled = NO;
        _radius = 20; _strength = 0.7; _appliedStyle = -1;

        _sheen = [CAGradientLayer layer];
        _sheen.startPoint = CGPointMake(0.2, 0);
        _sheen.endPoint = CGPointMake(0.8, 1);
        _sheen.locations = @[@0, @0.45, @1];
        _sheen.masksToBounds = YES;
        [self.layer addSublayer:_sheen];

        // Бегущий блик (shimmer) и пульсация (pulse / breathe), идея из LiquidGlassKit
        _bandHost = [CALayer layer];
        _bandHost.masksToBounds = YES;
        [self.layer addSublayer:_bandHost];
        _band = [CAGradientLayer layer];
        _band.startPoint = CGPointMake(0, 0.2);
        _band.endPoint = CGPointMake(1, 0.8);
        _band.locations = @[@0, @0.5, @1];
        [_bandHost addSublayer:_band];

        _pulse = [CALayer layer];
        _pulse.backgroundColor = [UIColor whiteColor].CGColor;
        _pulse.masksToBounds = YES;
        _pulse.opacity = 0;
        [self.layer addSublayer:_pulse];

        _border = [CAGradientLayer layer];
        _border.startPoint = CGPointMake(0, 0);
        _border.endPoint = CGPointMake(1, 1);
        [self.layer addSublayer:_border];

        _mask = [CAShapeLayer layer];
        _mask.fillColor = nil;
        _mask.strokeColor = [UIColor blackColor].CGColor;
        _mask.lineWidth = 1.2;
        _border.mask = _mask;
    }
    return self;
}

- (void)layoutSubviews {
    [super layoutSubviews];
    CGFloat s = self.strength;
    UIColor *w = [UIColor whiteColor];
    CGRect b = self.bounds;
    _sheen.frame = b;
    _sheen.cornerRadius = self.radius;
    _sheen.colors = @[ (id)[w colorWithAlphaComponent:0.30 * s].CGColor,
                       (id)[w colorWithAlphaComponent:0.07 * s].CGColor,
                       (id)[w colorWithAlphaComponent:0.0].CGColor ];
    _border.frame = b;
    _border.colors = @[ (id)[w colorWithAlphaComponent:0.95 * s].CGColor,
                        (id)[w colorWithAlphaComponent:0.06].CGColor,
                        (id)[w colorWithAlphaComponent:0.50 * s].CGColor ];
    CGRect r = CGRectInset(b, 0.6, 0.6);
    _mask.frame = b;
    _mask.path = [UIBezierPath bezierPathWithRoundedRect:r cornerRadius:MAX(self.radius - 0.6, 0)].CGPath;

    _bandHost.frame = b;
    _bandHost.cornerRadius = self.radius;
    _pulse.frame = b;
    _pulse.cornerRadius = self.radius;
    _band.frame = CGRectMake(-0.6 * b.size.width, 0, 0.6 * b.size.width, b.size.height);
    _band.colors = @[ (id)[w colorWithAlphaComponent:0.0].CGColor,
                      (id)[w colorWithAlphaComponent:0.35 * s].CGColor,
                      (id)[w colorWithAlphaComponent:0.0].CGColor ];
    [self updateAnim];
}

- (void)didMoveToWindow {
    [super didMoveToWindow];
    _appliedStyle = -1;
    [self updateAnim];
}

- (void)updateAnim {
    BOOL on = self.animated && gGlintAnim > 0 && self.window && !UIAccessibilityIsReduceMotionEnabled();
    NSInteger want = on ? gGlintAnim : 0;
    CGFloat w = self.bounds.size.width;
    if (want == _appliedStyle && fabs(w - _appliedW) < 0.5) return;
    _appliedStyle = want;
    _appliedW = w;
    [_band removeAllAnimations];
    [_pulse removeAllAnimations];
    _band.hidden = (want != 1);

    if (want == 1) {
        CABasicAnimation *a = [CABasicAnimation animationWithKeyPath:@"transform.translation.x"];
        a.fromValue = @0;
        a.toValue = @(w * 1.6);
        a.duration = 2.5;
        a.repeatCount = HUGE_VALF;
        [_band addAnimation:a forKey:@"shimmer"];
    } else if (want == 2 || want == 3) {
        CABasicAnimation *a = [CABasicAnimation animationWithKeyPath:@"opacity"];
        a.fromValue = @(want == 2 ? 0.0 : 0.05);
        a.toValue = @((want == 2 ? 0.30 : 0.18) * self.strength);
        a.duration = (want == 2 ? 0.75 : 1.5);
        a.autoreverses = YES;
        a.repeatCount = HUGE_VALF;
        a.timingFunction = [CAMediaTimingFunction functionWithName:kCAMediaTimingFunctionEaseInEaseOut];
        [_pulse addAnimation:a forKey:@"pulse"];
    }
}
@end

static void vgGlintA(UIView *host, NSInteger tag, BOOL on, CGFloat radius, CGRect frame, BOOL animated) {
    VGGlintView *g = (VGGlintView *)[host viewWithTag:tag];
    if (!on) { [g removeFromSuperview]; return; }
    if (!g) {
        g = [[VGGlintView alloc] initWithFrame:frame];
        g.tag = tag;
        [host addSubview:g];
    }
    g.frame = frame;
    g.radius = radius;
    g.strength = gGlintStr;
    g.animated = animated;
    [g setNeedsLayout];
    [host bringSubviewToFront:g];
}

static void vgGlint(UIView *host, NSInteger tag, BOOL on, CGFloat radius, CGRect frame) {
    vgGlintA(host, tag, on, radius, frame, NO);
}

// ---------- Тонировка иконок ----------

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
    ov.layer.cornerRadius = host.bounds.size.width * gCorner;
    ov.backgroundColor = color;
}

%hook SBIconView

- (void)layoutSubviews {
    %orig;

    UIView *label = vgValue(self, @"labelView");
    if ([label isKindOfClass:[UIView class]]) label.hidden = gHideLabels;

    UIView *iv = vgValue(self, @"iconImageView");
    if (![iv isKindOfClass:[UIView class]]) return;
    CGFloat radius = iv.bounds.size.width * gCorner;
    iv.layer.cornerCurve = kCACornerCurveContinuous;
    iv.layer.cornerRadius = radius;
    iv.layer.masksToBounds = fabs(gCorner - 0.2237) > 0.005;
    iv.alpha = gIconAlpha;

    // Размер иконок (визуальное масштабирование)
    CGFloat sc = vgBaseScale();
    iv.transform = CGAffineTransformMakeScale(sc, sc);

    Class folderCls = NSClassFromString(@"SBFolderIconView");
    if (folderCls && [self isKindOfClass:folderCls]) {
        vgGlint(iv, kGlintTag, gFolderGlass, radius, iv.bounds);
        return;
    }

    // Стиль иконок: 0 красочный, 1 тёмный, 2 прозрачный, 3 тонированный
    BOOL gray = (gIconStyle >= 1);
    UIColor *mult = nil;
    if (gIconStyle == 1) mult = [UIColor colorWithWhite:0.40 alpha:1.0];
    if (gIconStyle == 3) mult = [UIColor colorWithHue:gHue saturation:0.7 brightness:gBright alpha:1.0];
    vgOverlay(iv, kGrayTag, gray, [UIColor colorWithWhite:0.5 alpha:1.0], @"colorBlendMode");
    vgOverlay(iv, kTintTag, mult != nil, mult ?: [UIColor clearColor], @"multiplyBlendMode");
    iv.alpha = (gIconStyle == 2) ? MIN(0.6, gIconAlpha) : gIconAlpha;
    vgGlint(iv, kGlintTag, gGlint, radius, iv.bounds);
}

%end

// ---------- Стеклянный док ----------

%hook SBDockView

- (void)layoutSubviews {
    %orig;
    gDockView = self;
    self.hidden = gHideDock;
    vgUpdatePill();

    // Системная подложка дока перекрывает наше стекло, поэтому прячем её
    UIView *bg = vgValue(self, @"backgroundView");
    if ([bg isKindOfClass:[UIView class]]) bg.hidden = gGlassDock;

    UIVisualEffectView *glass = (UIVisualEffectView *)[self viewWithTag:kDockTag];
    if (!gGlassDock) { [glass removeFromSuperview]; [[self viewWithTag:kDockShadowTag] removeFromSuperview]; return; }

    if (!glass) {
        glass = [[UIVisualEffectView alloc] initWithEffect:vgGlassEffect()];
        glass.tag = kDockTag;
        glass.userInteractionEnabled = NO;
        glass.clipsToBounds = YES;
        glass.layer.cornerCurve = kCACornerCurveContinuous;
        glass.layer.cornerRadius = 32;
        [self insertSubview:glass atIndex:0];
    }
    BOOL reduce = UIAccessibilityIsReduceTransparencyEnabled();
    NSString *key = [NSString stringWithFormat:@"b%ld-%.2f-%d-%.2f-%d",
                     (long)gBlurLevel, gGlassSat, (int)gGlassTint, gHue, (int)reduce];
    if (![glass.accessibilityIdentifier isEqualToString:key]) {
        glass.effect = vgGlassEffect();
        glass.accessibilityIdentifier = key;
    }
    glass.backgroundColor = reduce ? [UIColor colorWithWhite:0.1 alpha:0.92] : [UIColor clearColor];
    glass.frame = CGRectInset(self.bounds, 10, 6);

    UIView *sh = [self viewWithTag:kDockShadowTag];
    if (!gGlassShadow) {
        [sh removeFromSuperview];
    } else {
        if (!sh) {
            sh = [[UIView alloc] init];
            sh.tag = kDockShadowTag;
            sh.userInteractionEnabled = NO;
            sh.backgroundColor = [UIColor colorWithWhite:0 alpha:0.01];
            sh.layer.shadowColor = [UIColor blackColor].CGColor;
            sh.layer.shadowOpacity = 0.22;
            sh.layer.shadowRadius = 12;
            sh.layer.shadowOffset = CGSizeMake(0, 4);
            [self insertSubview:sh atIndex:0];
        }
        sh.frame = glass.frame;
        sh.layer.cornerRadius = 32;
        sh.layer.shadowPath = [UIBezierPath bezierPathWithRoundedRect:sh.bounds cornerRadius:32].CGPath;
    }
    vgGlintA(glass.contentView, kGlintTag, gGlint, 32, glass.contentView.bounds, YES);
}

%end

// ---------- Центр управления ----------

%hook CCUIContentModuleContainerView
- (void)layoutSubviews {
    %orig;
    CGFloat w = self.bounds.size.width, h = self.bounds.size.height;
    if (w < 20 || h < 20) return;
    CGFloat r = self.layer.cornerRadius > 0 ? self.layer.cornerRadius : MIN(w, h) * 0.3;
    vgGlint(self, kGlintTag, gCCGlass, r, self.bounds);
}
%end

// ---------- Экран блокировки ----------

static void vgTextColor(id v, UIColor *c) {
    SEL s = @selector(setTextColor:);
    if (v && [v respondsToSelector:s]) ((void (*)(id, SEL, id))objc_msgSend)(v, s, c);
}

%hook PLPlatterView
- (void)layoutSubviews {
    %orig;
    if (self.bounds.size.width < 120) return;
    vgGlint(self, kGlintTag, gLockGlass, 23.5, self.bounds);
}
%end

%hook SBFLockScreenDateView
- (void)layoutSubviews {
    %orig;
    id timeLbl = vgValue(self, @"timeLabel");
    if (gLockClock) {
        UIColor *c = [UIColor colorWithHue:gHue saturation:0.30 brightness:1.0 alpha:1.0];
        vgTextColor(timeLbl, c);
        vgTextColor(vgValue(self, @"dateSubtitleView"), c);
    }
    if (gLockFont && timeLbl && [timeLbl respondsToSelector:@selector(font)]
                  && [timeLbl respondsToSelector:@selector(setFont:)]) {
        UIFont *f = ((UIFont *(*)(id, SEL))objc_msgSend)(timeLbl, @selector(font));
        NSDictionary *tr = [f.fontDescriptor objectForKey:UIFontDescriptorTraitsAttribute];
        CGFloat cur = [tr[UIFontWeightTrait] floatValue];
        if (f && fabs(cur - gLockWeight) > 0.02) {
            UIFont *nf = [UIFont systemFontOfSize:f.pointSize weight:gLockWeight];
            ((void (*)(id, SEL, id))objc_msgSend)(timeLbl, @selector(setFont:), nf);
        }
    }
}
%end

// ---------- Панель громкости ----------

@interface SBHUDView : UIView
@end

%hook SBHUDView
- (void)layoutSubviews {
    %orig;
    CGFloat w = self.bounds.size.width, h = self.bounds.size.height;
    if (w < 20 || h < 20) return;
    vgGlint(self, kGlintTag, gVolGlass, MIN(w, h) / 2.0, self.bounds);
}
%end

// ---------- Нижняя панель в режиме редактирования ----------

static id vgSharedIconController(void) {
    Class c = NSClassFromString(@"SBIconController");
    SEL s = NSSelectorFromString(@"sharedInstance");
    if (c && [c respondsToSelector:s]) return ((id (*)(id, SEL))objc_msgSend)(c, s);
    return nil;
}

static void vgOpenURL(NSString *s) {
    NSURL *u = [NSURL URLWithString:s];
    UIApplication *app = [UIApplication sharedApplication];
    if (u && [app respondsToSelector:@selector(openURL:options:completionHandler:)]) {
        [app openURL:u options:@{} completionHandler:nil];
    }
}

static void vgGoHomePage(void) {
    id ic = vgSharedIconController();
    SEL sel = NSSelectorFromString(@"scrollToIconListAtIndex:animate:");
    if (ic && [ic respondsToSelector:sel]) {
        ((void (*)(id, SEL, NSInteger, BOOL))objc_msgSend)(ic, sel, 0, YES);
    }
}

static UIColor *vgHex(uint32_t h) {
    return [UIColor colorWithRed:((h >> 16) & 0xFF) / 255.0 green:((h >> 8) & 0xFF) / 255.0
                            blue:(h & 0xFF) / 255.0 alpha:1.0];
}

static NSUserDefaults *vgDefs(void) {
    return [[NSUserDefaults alloc] initWithSuiteName:PREFS_ID];
}

// ----- Свой фон главного экрана -----

@interface VGBackgroundView : UIView
@end
@implementation VGBackgroundView {
    UIImageView *_photo;
    NSUInteger _photoLen;
}
+ (Class)layerClass { return [CAGradientLayer class]; }

- (instancetype)initWithFrame:(CGRect)f {
    if ((self = [super initWithFrame:f])) {
        self.userInteractionEnabled = NO;
        self.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
        CAGradientLayer *g = (CAGradientLayer *)self.layer;
        g.startPoint = CGPointMake(0.2, 0);
        g.endPoint = CGPointMake(0.8, 1);
        _photo = [[UIImageView alloc] initWithFrame:self.bounds];
        _photo.contentMode = UIViewContentModeScaleAspectFill;
        _photo.clipsToBounds = YES;
        _photo.autoresizingMask = self.autoresizingMask;
        [self addSubview:_photo];
    }
    return self;
}

- (void)update {
    static const uint32_t presets[5][2] = {
        {0x1B2735, 0x090A0F}, {0x4A7DFF, 0x7B61FF}, {0x0F5132, 0x1E8E94},
        {0xE5533D, 0xE0A030}, {0x0F2027, 0x2C5364}
    };
    CAGradientLayer *g = (CAGradientLayer *)self.layer;
    BOOL usePhoto = (gBgMode == 3 && gBgPhoto.length > 0);
    if (usePhoto) {
        if (_photoLen != gBgPhoto.length || !_photo.image) {
            _photo.image = [UIImage imageWithData:gBgPhoto];
            _photoLen = gBgPhoto.length;
        }
        _photo.hidden = NO;
        g.colors = @[ (id)[UIColor blackColor].CGColor, (id)[UIColor blackColor].CGColor ];
        return;
    }
    _photo.hidden = YES;
    if (gBgMode == 2) {
        g.colors = @[ (id)[UIColor colorWithHue:gBgHue saturation:0.6 brightness:0.40 alpha:1].CGColor,
                      (id)[UIColor colorWithHue:gBgHue saturation:0.7 brightness:0.16 alpha:1].CGColor ];
    } else {
        NSInteger i = MAX(0, MIN(4, gBgPreset));
        g.colors = @[ (id)vgHex(presets[i][0]).CGColor, (id)vgHex(presets[i][1]).CGColor ];
    }
    // Живой фон: градиент медленно «плывёт»
    if (gBgAnimated && !UIAccessibilityIsReduceMotionEnabled()) {
        if (![g animationForKey:@"vgflow"]) {
            NSArray *a = @[ [NSValue valueWithCGPoint:CGPointMake(0.2, 0.0)], [NSValue valueWithCGPoint:CGPointMake(0.95, 0.25)],
                            [NSValue valueWithCGPoint:CGPointMake(0.8, 1.0)], [NSValue valueWithCGPoint:CGPointMake(0.05, 0.75)],
                            [NSValue valueWithCGPoint:CGPointMake(0.2, 0.0)] ];
            NSArray *b = @[ [NSValue valueWithCGPoint:CGPointMake(0.8, 1.0)], [NSValue valueWithCGPoint:CGPointMake(0.05, 0.75)],
                            [NSValue valueWithCGPoint:CGPointMake(0.2, 0.0)], [NSValue valueWithCGPoint:CGPointMake(0.95, 0.25)],
                            [NSValue valueWithCGPoint:CGPointMake(0.8, 1.0)] ];
            CAKeyframeAnimation *s = [CAKeyframeAnimation animationWithKeyPath:@"startPoint"];
            s.values = a; s.duration = 16; s.repeatCount = HUGE_VALF;
            CAKeyframeAnimation *e = [CAKeyframeAnimation animationWithKeyPath:@"endPoint"];
            e.values = b; e.duration = 16; e.repeatCount = HUGE_VALF;
            [g addAnimation:s forKey:@"vgflow"];
            [g addAnimation:e forKey:@"vgflow2"];
        }
    } else {
        [g removeAnimationForKey:@"vgflow"];
        [g removeAnimationForKey:@"vgflow2"];
    }
}
@end

static VGBackgroundView *gBG = nil;

static void vgApplyBackground(void) {
    id ic = vgSharedIconController();
    UIView *host = [ic isKindOfClass:[UIViewController class]] ? [(UIViewController *)ic view] : nil;
    if (!host) return;
    if (gBgMode == 0) { [gBG removeFromSuperview]; return; }
    if (!gBG) gBG = [[VGBackgroundView alloc] initWithFrame:host.bounds];
    if (gBG.superview != host) [host insertSubview:gBG atIndex:0];
    gBG.frame = host.bounds;
    [gBG update];
}

// Кнопка «Обои» на панели: переключает готовые фоны
static void vgCycleBackground(void) {
    NSUserDefaults *d = vgDefs();
    NSInteger p = (gBgMode == 1) ? (gBgPreset + 1) % 5 : gBgPreset;
    [d setInteger:p forKey:@"bgPreset"];
    [d setInteger:1 forKey:@"bgMode"];
    gBgPreset = p; gBgMode = 1;
    vgApplyBackground();
}

// ----- Живое обновление иконок -----

static void vgWalk(UIView *v, Class cls) {
    if (cls && [v isKindOfClass:cls]) [v setNeedsLayout];
    for (UIView *sub in v.subviews) vgWalk(sub, cls);
}

static void vgRelayoutAll(void) {
    id ic = vgSharedIconController();
    if ([ic isKindOfClass:[UIViewController class]]) {
        vgWalk([(UIViewController *)ic view], NSClassFromString(@"SBIconView"));
    }
    [gDockView setNeedsLayout];
}

static void vgSetDefault(NSString *key, id value) {
    [vgDefs() setObject:value forKey:key];
    loadPrefs();
    vgRelayoutAll();
}

// ----- Свои карточки: виджеты и быстрые настройки -----

@interface VGGlassCard : UIVisualEffectView
@end
@implementation VGGlassCard
- (instancetype)init {
    if ((self = [super initWithEffect:[UIBlurEffect effectWithStyle:UIBlurEffectStyleSystemMaterialDark]])) {
        self.clipsToBounds = YES;
        self.layer.cornerRadius = 30;
        self.layer.cornerCurve = kCACornerCurveContinuous;
    }
    return self;
}
- (void)layoutSubviews {
    [super layoutSubviews];
    vgGlintA(self.contentView, kGlintTag, YES, 30, self.contentView.bounds, YES);
}
- (UIStackView *)installStack:(NSArray<UIView *> *)rows {
    UIStackView *st = [[UIStackView alloc] initWithArrangedSubviews:rows];
    st.axis = UILayoutConstraintAxisVertical;
    st.spacing = 14;
    st.translatesAutoresizingMaskIntoConstraints = NO;
    [self.contentView addSubview:st];
    [NSLayoutConstraint activateConstraints:@[
        [st.topAnchor constraintEqualToAnchor:self.contentView.topAnchor constant:22],
        [st.bottomAnchor constraintEqualToAnchor:self.contentView.bottomAnchor constant:-22],
        [st.leadingAnchor constraintEqualToAnchor:self.contentView.leadingAnchor constant:22],
        [st.trailingAnchor constraintEqualToAnchor:self.contentView.trailingAnchor constant:-22],
    ]];
    return st;
}
@end

static UILabel *vgLabel(NSString *t, CGFloat size, UIFontWeight w, UIColor *c) {
    UILabel *l = [[UILabel alloc] init];
    l.text = t; l.textColor = c; l.font = [UIFont systemFontOfSize:size weight:w];
    return l;
}

@interface VGWidgetCard : VGGlassCard
@end
@implementation VGWidgetCard {
    UILabel *_time, *_date, *_bat;
    UIProgressView *_bar;
    NSTimer *_timer;
}
- (instancetype)init {
    if ((self = [super init])) {
        _time = vgLabel(@"", 76, UIFontWeightThin, [UIColor whiteColor]);
        _date = vgLabel(@"", 18, UIFontWeightMedium, vgHex(0xBDBDC7));
        _bat  = vgLabel(@"", 15, UIFontWeightSemibold, [UIColor whiteColor]);
        _bar  = [[UIProgressView alloc] initWithProgressViewStyle:UIProgressViewStyleDefault];
        _bar.progressTintColor = [UIColor colorWithHue:gHue saturation:0.5 brightness:1 alpha:1];
        _bar.trackTintColor = [UIColor colorWithWhite:1 alpha:0.18];
        [self installStack:@[_time, _date, _bat, _bar]];
        [UIDevice currentDevice].batteryMonitoringEnabled = YES;
        [self tick];
    }
    return self;
}
- (void)tick {
    static NSDateFormatter *tf, *df;
    if (!tf) {
        NSLocale *ru = [NSLocale localeWithLocaleIdentifier:@"ru_RU"];
        tf = [[NSDateFormatter alloc] init]; tf.dateFormat = @"HH:mm"; tf.locale = ru;
        df = [[NSDateFormatter alloc] init]; df.dateFormat = @"EEEE, d MMMM"; df.locale = ru;
    }
    NSDate *now = [NSDate date];
    _time.text = [tf stringFromDate:now];
    _date.text = [df stringFromDate:now];
    float lvl = [UIDevice currentDevice].batteryLevel;
    if (lvl < 0) lvl = 0;
    UIDeviceBatteryState st = [UIDevice currentDevice].batteryState;
    BOOL charging = (st == UIDeviceBatteryStateCharging || st == UIDeviceBatteryStateFull);
    _bat.text = [NSString stringWithFormat:@"Заряд %d%%%@", (int)lroundf(lvl * 100), charging ? @" · заряжается" : @""];
    _bar.progress = lvl;
}
- (void)didMoveToWindow {
    [super didMoveToWindow];
    [_timer invalidate]; _timer = nil;
    if (self.window) {
        __weak VGWidgetCard *w = self;
        _timer = [NSTimer scheduledTimerWithTimeInterval:1.0 repeats:YES block:^(NSTimer *t) { [w tick]; }];
    }
}
@end

@interface VGQuickCard : VGGlassCard
@end
@implementation VGQuickCard
- (instancetype)init {
    if ((self = [super init])) {
        UILabel *title = vgLabel(@"Быстрые настройки", 22, UIFontWeightBold, [UIColor whiteColor]);

        UISegmentedControl *seg = [[UISegmentedControl alloc] initWithItems:@[@"Красочный", @"Тёмный", @"Прозрачный", @"Тонирован."]];
        seg.selectedSegmentIndex = gIconStyle;
        NSDictionary *a = @{ NSForegroundColorAttributeName: [UIColor whiteColor],
                             NSFontAttributeName: [UIFont systemFontOfSize:10.5 weight:UIFontWeightSemibold] };
        [seg setTitleTextAttributes:a forState:UIControlStateNormal];
        [seg setTitleTextAttributes:a forState:UIControlStateSelected];
        seg.selectedSegmentTintColor = vgHex(0x5A5B66);
        [seg addTarget:self action:@selector(qsStyle:) forControlEvents:UIControlEventValueChanged];

        UISlider *hue = [[UISlider alloc] init];
        hue.minimumValue = 0; hue.maximumValue = 1; hue.value = gHue;
        [hue addTarget:self action:@selector(qsHue:) forControlEvents:UIControlEventValueChanged];

        UISlider *br = [[UISlider alloc] init];
        br.minimumValue = 0.2; br.maximumValue = 1; br.value = gBright;
        [br addTarget:self action:@selector(qsBright:) forControlEvents:UIControlEventValueChanged];

        UISwitch *glint = [[UISwitch alloc] init];
        glint.on = gGlint;
        [glint addTarget:self action:@selector(qsGlint:) forControlEvents:UIControlEventValueChanged];
        UIStackView *glintRow = [[UIStackView alloc] initWithArrangedSubviews:@[vgLabel(@"Блик", 16, UIFontWeightRegular, [UIColor whiteColor]), glint]];

        UIButton *all = [UIButton buttonWithType:UIButtonTypeSystem];
        [all setTitle:@"Все настройки" forState:UIControlStateNormal];
        all.titleLabel.font = [UIFont systemFontOfSize:16 weight:UIFontWeightSemibold];
        [all addTarget:self action:@selector(qsAll) forControlEvents:UIControlEventTouchUpInside];

        [self installStack:@[title, seg,
                             vgLabel(@"Оттенок", 14, UIFontWeightMedium, vgHex(0xBDBDC7)), hue,
                             vgLabel(@"Яркость", 14, UIFontWeightMedium, vgHex(0xBDBDC7)), br,
                             glintRow, all]];
    }
    return self;
}
- (void)qsStyle:(UISegmentedControl *)s { vgSetDefault(@"iconStyle", @(s.selectedSegmentIndex)); }
- (void)qsHue:(UISlider *)s    { vgSetDefault(@"hue", @(s.value)); }
- (void)qsBright:(UISlider *)s { vgSetDefault(@"brightness", @(s.value)); }
- (void)qsGlint:(UISwitch *)s  { vgSetDefault(@"glintEnabled", @(s.isOn)); }
- (void)qsAll { vgOpenURL(@"prefs:root=VoidGlass"); }
@end

@interface VGDimView : UIView
@property (nonatomic, weak) UIView *card;
@end
@implementation VGDimView
- (instancetype)initWithFrame:(CGRect)f {
    if ((self = [super initWithFrame:f])) {
        UITapGestureRecognizer *t = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(tapped:)];
        t.cancelsTouchesInView = NO;
        [self addGestureRecognizer:t];
    }
    return self;
}
- (void)tapped:(UITapGestureRecognizer *)g {
    if (!CGRectContainsPoint(self.card.frame, [g locationInView:self])) {
        [UIView animateWithDuration:0.18 animations:^{ self.alpha = 0; }
                         completion:^(BOOL f) { [self removeFromSuperview]; }];
    }
}
@end

@interface VGPassView : UIView
@end
@implementation VGPassView
- (UIView *)hitTest:(CGPoint)p withEvent:(UIEvent *)e {
    UIView *v = [super hitTest:p withEvent:e];
    return v == self ? nil : v;
}
@end

@interface VGPassWindow : UIWindow
@end
@implementation VGPassWindow
- (UIView *)hitTest:(CGPoint)p withEvent:(UIEvent *)e {
    UIView *v = [super hitTest:p withEvent:e];
    return (v == self || v == self.rootViewController.view) ? nil : v;
}
@end

@interface VGPanelController : UIViewController
@end
@implementation VGPanelController

- (void)loadView { self.view = [[VGPassView alloc] init]; }

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor clearColor];

    NSArray *items = @[ @[@"photo", @"Обои"],
                        @[@"house", @"Главная"],
                        @[@"rectangle.grid.2x2", @"Виджеты"],
                        @[@"gearshape", @"Настройки"] ];

    UIStackView *row = [[UIStackView alloc] init];
    row.axis = UILayoutConstraintAxisHorizontal;
    row.distribution = UIStackViewDistributionFillEqually;
    row.translatesAutoresizingMaskIntoConstraints = NO;
    [self.view addSubview:row];
    [NSLayoutConstraint activateConstraints:@[
        [row.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor constant:16],
        [row.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor constant:-16],
        [row.bottomAnchor constraintEqualToAnchor:self.view.safeAreaLayoutGuide.bottomAnchor constant:-10],
    ]];

    UIImageSymbolConfiguration *cfg =
        [UIImageSymbolConfiguration configurationWithPointSize:26 weight:UIImageSymbolWeightMedium];

    for (NSUInteger i = 0; i < items.count; i++) {
        UIBlurEffect *blur = [UIBlurEffect effectWithStyle:UIBlurEffectStyleSystemUltraThinMaterialDark];
        UIVisualEffectView *circle = [[UIVisualEffectView alloc] initWithEffect:blur];
        circle.clipsToBounds = YES;
        circle.layer.cornerRadius = 32;
        [circle.widthAnchor constraintEqualToConstant:64].active = YES;
        [circle.heightAnchor constraintEqualToConstant:64].active = YES;

        UIButton *b = [UIButton buttonWithType:UIButtonTypeCustom];
        [b setImage:[UIImage systemImageNamed:items[i][0] withConfiguration:cfg]
           forState:UIControlStateNormal];
        b.tintColor = [UIColor whiteColor];
        b.tag = (NSInteger)i;
        [b addTarget:self action:@selector(tapped:) forControlEvents:UIControlEventTouchUpInside];
        b.frame = CGRectMake(0, 0, 64, 64);
        [circle.contentView addSubview:b];
        vgGlintA(circle.contentView, kGlintTag, YES, 32, CGRectMake(0, 0, 64, 64), YES);

        UILabel *l = [[UILabel alloc] init];
        l.text = items[i][1];
        l.textColor = [UIColor whiteColor];
        l.font = [UIFont systemFontOfSize:15 weight:UIFontWeightSemibold];

        UIStackView *col = [[UIStackView alloc] initWithArrangedSubviews:@[circle, l]];
        col.axis = UILayoutConstraintAxisVertical;
        col.alignment = UIStackViewAlignmentCenter;
        col.spacing = 8;
        [row addArrangedSubview:col];
    }
}

- (void)presentCard:(UIView *)card {
    [[self.view viewWithTag:0x56475D01] removeFromSuperview];
    VGDimView *dim = [[VGDimView alloc] initWithFrame:self.view.bounds];
    dim.tag = 0x56475D01;
    dim.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    dim.backgroundColor = [UIColor colorWithWhite:0 alpha:0.35];
    card.translatesAutoresizingMaskIntoConstraints = NO;
    [dim addSubview:card];
    dim.card = card;
    [NSLayoutConstraint activateConstraints:@[
        [card.centerXAnchor constraintEqualToAnchor:dim.centerXAnchor],
        [card.centerYAnchor constraintEqualToAnchor:dim.centerYAnchor constant:-40],
        [card.widthAnchor constraintEqualToConstant:MIN(340, self.view.bounds.size.width - 32)],
    ]];
    dim.alpha = 0;
    [self.view addSubview:dim];
    [UIView animateWithDuration:0.2 animations:^{ dim.alpha = 1; }];
}

- (void)tapped:(UIButton *)b {
    switch (b.tag) {
        case 0: vgCycleBackground(); break;                                   // Обои: свои фоны
        case 1: vgGoHomePage(); break;                                        // Главная
        case 2: [self presentCard:[[VGWidgetCard alloc] init]]; break;       // Виджеты: свои
        case 3: [self presentCard:[[VGQuickCard alloc] init]]; break;        // Настройки: свои
    }
}

@end

static VGPanelController *gPanelVC = nil;      // панель внутри экрана «Домой»
static VGPassWindow *gPanelWindow = nil;       // запасной вариант: своё окно
static UIView *gPanelView = nil;
static BOOL gPanelShown = NO;
static BOOL gWantEditing = NO;
static BOOL gPollKnown = NO;

static void vgSetEditing(BOOL editing) {
    if (!gEditPanel) editing = NO;
    if (editing == gPanelShown) return;
    gPanelShown = editing;
    vgUpdatePill();

    if (editing) {
        id ic = vgSharedIconController();
        UIView *host = [ic isKindOfClass:[UIViewController class]] ? [(UIViewController *)ic view] : nil;
        if (host) {
            if (!gPanelVC) gPanelVC = [[VGPanelController alloc] init];
            if (gPanelVC.parentViewController != ic) {
                [(UIViewController *)ic addChildViewController:gPanelVC];
                [gPanelVC didMoveToParentViewController:(UIViewController *)ic];
            }
            gPanelView = gPanelVC.view;
            gPanelView.frame = host.bounds;
            gPanelView.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
            [host addSubview:gPanelView];
            [host bringSubviewToFront:gPanelView];
        } else {
            if (!gPanelWindow) {
                gPanelWindow = [[VGPassWindow alloc] initWithFrame:[UIScreen mainScreen].bounds];
                gPanelWindow.windowLevel = UIWindowLevelNormal + 100;
                gPanelWindow.backgroundColor = [UIColor clearColor];
                gPanelWindow.rootViewController = [[VGPanelController alloc] init];
            }
            gPanelWindow.hidden = NO;
            gPanelView = gPanelWindow;
        }
        gPanelView.alpha = 0;
        [UIView animateWithDuration:0.25 animations:^{
            gPanelView.alpha = 1;
            gDockView.alpha = 0;
        }];
    } else {
        UIView *v = gPanelView;
        [UIView animateWithDuration:0.2 animations:^{
            v.alpha = 0;
            gDockView.alpha = 1;
        } completion:^(BOOL f) {
            if (gPanelShown) return;
            if (v == gPanelWindow) gPanelWindow.hidden = YES; else [v removeFromSuperview];
        }];
    }
}

// Опрашиваем SpringBoard: если он умеет сказать, идёт ли редактирование, верим ему
static void vgPoll(void) {
    id ic = vgSharedIconController();
    if (!ic) return;
    NSMutableArray *objs = [NSMutableArray arrayWithObject:ic];
    id mgr = vgValue(ic, @"iconManager");
    if (mgr) [objs addObject:mgr];
    SEL sel = NSSelectorFromString(@"isEditing");
    BOOL known = NO, editing = NO;
    for (id o in objs) {
        if ([o respondsToSelector:sel]) {
            known = YES;
            if (((BOOL (*)(id, SEL))objc_msgSend)(o, sel)) editing = YES;
        }
    }
    if (known) { gPollKnown = YES; vgSetEditing(editing); }
}

// Запасной путь: хуки сообщают о редактировании, берём последнее состояние
static void vgRequestEditing(BOOL e) {
    if (gPollKnown) return;
    dispatch_async(dispatch_get_main_queue(), ^{
        gWantEditing = e;
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.25 * NSEC_PER_SEC)),
                       dispatch_get_main_queue(), ^{ vgSetEditing(gWantEditing); });
    });
}

// ---------- Размытие при листании страниц ----------

@interface SBIconScrollView : UIScrollView
@end

static const NSInteger kSwipeBlurTag = 0x56475B01;

static void vgSwipeBlur(UIScrollView *sv) {
    UIView *sup = sv.superview;
    if (!sup) return;
    UIView *old = [sup viewWithTag:kSwipeBlurTag];
    CGFloat w = sv.bounds.size.width;
    if (!gSwipeBlur || w < 1 || sv.contentSize.width < w * 1.01) { [old removeFromSuperview]; return; }

    UIVisualEffectView *bv = (UIVisualEffectView *)old;
    if (!bv) {
        bv = [[UIVisualEffectView alloc] initWithEffect:
              [UIBlurEffect effectWithStyle:UIBlurEffectStyleSystemUltraThinMaterial]];
        bv.tag = kSwipeBlurTag;
        bv.userInteractionEnabled = NO;
        bv.alpha = 0;
        [sup insertSubview:bv aboveSubview:sv];
    }
    bv.frame = sv.frame;
    CGFloat p = sv.contentOffset.x / w;
    CGFloat frac = fabs(p - round(p));            // 0 в центре страницы, 0.5 между страницами
    bv.alpha = MIN(1.0, frac * 2.0) * gSwipeStr;
}

// Эффекты листания страниц: масштаб, карусель, веер
static void vgPageFx(UIScrollView *sv) {
    CGFloat w = sv.bounds.size.width;
    if (w < 1) return;
    CGFloat off = sv.contentOffset.x;
    for (UIView *pg in sv.subviews) {
        if (![NSStringFromClass([pg class]) containsString:@"IconListView"]) continue;
        CGFloat rel = (pg.center.x - (off + w / 2)) / w;      // 0 = страница по центру
        rel = MAX(-1.5, MIN(1.5, rel));
        BOOL marked = [pg.accessibilityIdentifier isEqualToString:@"vgfx"];
        if (gPageFx == 0 || fabs(rel) < 0.002) {
            if (marked || !CATransform3DIsIdentity(pg.layer.transform)) {
                pg.layer.transform = CATransform3DIdentity;
                if (marked) { pg.alpha = 1; pg.accessibilityIdentifier = nil; }
            }
            continue;
        }
        CGFloat a = MIN(fabs(rel), 1.0);
        CATransform3D t = CATransform3DIdentity;
        t.m34 = -1.0 / 900.0;
        if (gPageFx == 1) {
            CGFloat s = 1 - 0.18 * a;
            t = CATransform3DScale(t, s, s, 1);
            pg.alpha = 1 - 0.45 * a;
        } else if (gPageFx == 2) {
            t = CATransform3DRotate(t, -rel * 0.7, 0, 1, 0);
            CGFloat s = 1 - 0.12 * a;
            t = CATransform3DScale(t, s, s, 1);
            pg.alpha = 1 - 0.35 * a;
        } else {
            t = CATransform3DTranslate(t, 0, 60 * a, 0);
            t = CATransform3DRotate(t, rel * 0.35, 0, 0, 1);
            pg.alpha = 1 - 0.40 * a;
        }
        pg.layer.transform = t;
        pg.accessibilityIdentifier = @"vgfx";
    }
}

%hook SBIconScrollView
- (void)setContentOffset:(CGPoint)o { %orig; vgSwipeBlur(self); vgPageFx(self); }
- (void)layoutSubviews { %orig; vgSwipeBlur(self); vgPageFx(self); }
%end

// ---------- Своя клавиатура ----------

@interface VGKeyboardView : UIView
@property (nonatomic, copy) void (^onText)(NSString *);
@property (nonatomic, copy) void (^onDelete)(void);
@property (nonatomic, copy) void (^onGo)(void);
@end

@implementation VGKeyboardView {
    BOOL _ru, _shift;
    CGFloat _builtW;
}

- (instancetype)initWithFrame:(CGRect)f {
    if ((self = [super initWithFrame:f])) {
        _ru = YES;
        self.backgroundColor = [UIColor colorWithWhite:0.05 alpha:0.55];
    }
    return self;
}

- (void)layoutSubviews {
    [super layoutSubviews];
    if (fabs(_builtW - self.bounds.size.width) > 0.5) [self rebuild];
}

- (UIButton *)keyTitle:(NSString *)t symbol:(NSString *)sym frame:(CGRect)fr
                action:(SEL)a blue:(BOOL)blue alpha:(CGFloat)alpha {
    UIButton *b = [UIButton buttonWithType:UIButtonTypeCustom];
    b.frame = fr;
    b.backgroundColor = blue ? vgHex(0x0A84FF) : [UIColor colorWithWhite:1 alpha:alpha];
    b.layer.cornerRadius = 8;
    b.layer.cornerCurve = kCACornerCurveContinuous;
    if (sym) {
        UIImageSymbolConfiguration *cfg =
            [UIImageSymbolConfiguration configurationWithPointSize:18 weight:UIImageSymbolWeightMedium];
        [b setImage:[UIImage systemImageNamed:sym withConfiguration:cfg] forState:UIControlStateNormal];
        b.tintColor = [UIColor whiteColor];
    }
    if (t) {
        [b setTitle:t forState:UIControlStateNormal];
        [b setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
        b.titleLabel.font = [UIFont systemFontOfSize:20 weight:UIFontWeightRegular];
    }
    [b addTarget:self action:a forControlEvents:UIControlEventTouchUpInside];
    [self addSubview:b];
    return b;
}

- (void)rebuild {
    for (UIView *v in [self.subviews copy]) [v removeFromSuperview];
    _builtW = self.bounds.size.width;

    NSArray *rows = _ru ? @[@"йцукенгшщзхъ", @"фывапролджэ", @"ячсмитьбю"]
                        : @[@"qwertyuiop", @"asdfghjkl", @"zxcvbnm"];
    CGFloat W = self.bounds.size.width, m = 5, gap = 5, kh = 42, vg = 10;
    NSUInteger maxN = [rows[0] length];
    CGFloat kw = (W - 2 * m - (maxN - 1) * gap) / maxN;
    CGFloat y = 8;

    for (NSUInteger r = 0; r < 3; r++) {
        NSString *row = rows[r];
        NSUInteger n = row.length;
        BOOL third = (r == 2);
        CGFloat special = third ? kw * 1.4 : 0;
        CGFloat total = n * kw + (n - 1) * gap + (third ? 2 * (special + gap) : 0);
        CGFloat x = (W - total) / 2;
        if (third) {
            [self keyTitle:nil symbol:(_shift ? @"shift.fill" : @"shift")
                     frame:CGRectMake(x, y, special, kh) action:@selector(shiftTap)
                      blue:NO alpha:(_shift ? 0.40 : 0.12)];
            x += special + gap;
        }
        for (NSUInteger i = 0; i < n; i++) {
            NSString *ch = [row substringWithRange:NSMakeRange(i, 1)];
            if (_shift) ch = [ch uppercaseString];
            [self keyTitle:ch symbol:nil frame:CGRectMake(x, y, kw, kh)
                    action:@selector(letterTap:) blue:NO alpha:0.18];
            x += kw + gap;
        }
        if (third) {
            [self keyTitle:nil symbol:@"delete.left" frame:CGRectMake(x, y, special, kh)
                    action:@selector(delTap) blue:NO alpha:0.12];
        }
        y += kh + vg;
    }

    CGFloat lw = kw * 1.8, gw = kw * 3.0;
    UIButton *lang = [self keyTitle:(_ru ? @"RU" : @"EN") symbol:nil frame:CGRectMake(m, y, lw, kh)
                             action:@selector(langTap) blue:NO alpha:0.12];
    lang.titleLabel.font = [UIFont systemFontOfSize:16 weight:UIFontWeightSemibold];
    UIButton *space = [self keyTitle:(_ru ? @"пробел" : @"space") symbol:nil
                               frame:CGRectMake(m + lw + gap, y, W - 2 * m - lw - gw - 2 * gap, kh)
                              action:@selector(spaceTap) blue:NO alpha:0.18];
    space.titleLabel.font = [UIFont systemFontOfSize:15 weight:UIFontWeightRegular];
    UIButton *go = [self keyTitle:@"Найти" symbol:nil frame:CGRectMake(W - m - gw, y, gw, kh)
                           action:@selector(goTap) blue:YES alpha:0];
    go.titleLabel.font = [UIFont systemFontOfSize:16 weight:UIFontWeightSemibold];
}

- (void)letterTap:(UIButton *)b {
    NSString *t = [b titleForState:UIControlStateNormal];
    if (self.onText && t) self.onText(t);
    if (_shift) { _shift = NO; [self rebuild]; }
}
- (void)shiftTap { _shift = !_shift; [self rebuild]; }
- (void)langTap  { _ru = !_ru; _shift = NO; [self rebuild]; }
- (void)delTap   { if (self.onDelete) self.onDelete(); }
- (void)spaceTap { if (self.onText) self.onText(@" "); }
- (void)goTap    { if (self.onGo) self.onGo(); }
@end

// ---------- Свой поиск ----------

static NSArray<NSDictionary *> *vgInstalledApps(void) {
    NSMutableArray *out = [NSMutableArray array];
    Class c = NSClassFromString(@"LSApplicationWorkspace");
    SEL dw = NSSelectorFromString(@"defaultWorkspace");
    id ws = (c && [c respondsToSelector:dw]) ? ((id (*)(id, SEL))objc_msgSend)(c, dw) : nil;
    SEL all = NSSelectorFromString(@"allInstalledApplications");
    NSArray *apps = (ws && [ws respondsToSelector:all]) ? ((id (*)(id, SEL))objc_msgSend)(ws, all) : nil;
    for (id a in apps) {
        NSString *name = vgValue(a, @"localizedName");
        NSString *bid = vgValue(a, @"applicationIdentifier");
        NSArray *tags = vgValue(a, @"appTags");
        if (![name isKindOfClass:[NSString class]] || ![bid isKindOfClass:[NSString class]] || !name.length) continue;
        if ([tags isKindOfClass:[NSArray class]] && [tags containsObject:@"hidden"]) continue;
        [out addObject:@{ @"name": name, @"bid": bid }];
    }
    [out sortUsingComparator:^NSComparisonResult(NSDictionary *x, NSDictionary *y) {
        return [x[@"name"] localizedCaseInsensitiveCompare:y[@"name"]];
    }];
    return out;
}

static UIImage *vgAppIcon(NSString *bid) {
    Class c = [UIImage class];
    SEL s = NSSelectorFromString(@"_applicationIconImageForBundleIdentifier:format:scale:");
    if ([c respondsToSelector:s]) {
        return ((UIImage *(*)(id, SEL, id, int, CGFloat))objc_msgSend)(c, s, bid, 2, [UIScreen mainScreen].scale);
    }
    return nil;
}

static void vgLaunchApp(NSString *bid) {
    UIApplication *app = [UIApplication sharedApplication];
    SEL s = NSSelectorFromString(@"launchApplicationWithIdentifier:suspended:");
    if ([app respondsToSelector:s]) {
        ((BOOL (*)(id, SEL, id, BOOL))objc_msgSend)(app, s, bid, NO);
        return;
    }
    Class c = NSClassFromString(@"LSApplicationWorkspace");
    SEL dw = NSSelectorFromString(@"defaultWorkspace");
    id ws = (c && [c respondsToSelector:dw]) ? ((id (*)(id, SEL))objc_msgSend)(c, dw) : nil;
    SEL o = NSSelectorFromString(@"openApplicationWithBundleID:");
    if (ws && [ws respondsToSelector:o]) ((BOOL (*)(id, SEL, id))objc_msgSend)(ws, o, bid);
}

@interface VGSearchView : UIView
@end

@implementation VGSearchView {
    NSMutableString *_q;
    NSArray<NSDictionary *> *_apps;
    NSArray<NSDictionary *> *_shown;
    UIView *_field;
    UILabel *_qLabel;
    UIButton *_cancel;
    UIView *_box;
    VGKeyboardView *_kb;
}

- (instancetype)initWithFrame:(CGRect)f {
    if ((self = [super initWithFrame:f])) {
        self.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
        _q = [NSMutableString string];
        _apps = vgInstalledApps();

        UIVisualEffectView *bg = [[UIVisualEffectView alloc] initWithEffect:
            [UIBlurEffect effectWithStyle:UIBlurEffectStyleSystemThickMaterialDark]];
        bg.frame = self.bounds;
        bg.autoresizingMask = self.autoresizingMask;
        [self addSubview:bg];

        _field = [[UIView alloc] init];
        _field.backgroundColor = [UIColor colorWithWhite:1 alpha:0.14];
        _field.layer.cornerRadius = 24;
        _field.layer.cornerCurve = kCACornerCurveContinuous;
        UIImageSymbolConfiguration *cfg =
            [UIImageSymbolConfiguration configurationWithPointSize:17 weight:UIImageSymbolWeightMedium];
        UIImageView *mag = [[UIImageView alloc] initWithImage:
            [UIImage systemImageNamed:@"magnifyingglass" withConfiguration:cfg]];
        mag.tintColor = [UIColor whiteColor];
        mag.frame = CGRectMake(14, 14, 20, 20);
        [_field addSubview:mag];
        _qLabel = vgLabel(@"", 19, UIFontWeightRegular, [UIColor whiteColor]);
        [_field addSubview:_qLabel];
        [self addSubview:_field];

        _cancel = [UIButton buttonWithType:UIButtonTypeSystem];
        [_cancel setTitle:@"Отмена" forState:UIControlStateNormal];
        _cancel.titleLabel.font = [UIFont systemFontOfSize:17 weight:UIFontWeightRegular];
        [_cancel addTarget:self action:@selector(close) forControlEvents:UIControlEventTouchUpInside];
        [self addSubview:_cancel];

        _box = [[UIView alloc] init];
        [self addSubview:_box];

        _kb = [[VGKeyboardView alloc] init];
        __weak VGSearchView *ws = self;
        _kb.onText = ^(NSString *t) { [ws typed:t]; };
        _kb.onDelete = ^{ [ws backspace]; };
        _kb.onGo = ^{ [ws go]; };
        [self addSubview:_kb];
    }
    return self;
}

- (void)layoutSubviews {
    [super layoutSubviews];
    CGFloat W = self.bounds.size.width, H = self.bounds.size.height;
    UIEdgeInsets si = self.safeAreaInsets;
    CGFloat top = MAX(si.top, 20) + 10;
    _cancel.frame = CGRectMake(W - 16 - 66, top, 66, 48);
    _field.frame = CGRectMake(16, top, W - 36 - 66, 48);
    _qLabel.frame = CGRectMake(44, 0, _field.bounds.size.width - 56, 48);
    CGFloat kbH = 216 + si.bottom;
    _kb.frame = CGRectMake(0, H - kbH, W, kbH);
    _box.frame = CGRectMake(16, top + 60, W - 32, _kb.frame.origin.y - (top + 60) - 8);
    [self refresh];
}

- (void)refresh {
    for (UIView *v in [_box.subviews copy]) [v removeFromSuperview];
    NSString *q = [_q lowercaseString];
    _qLabel.text = _q.length ? _q : @"Поиск";
    _qLabel.textColor = _q.length ? [UIColor whiteColor] : [UIColor colorWithWhite:1 alpha:0.5];

    NSMutableArray *res = [NSMutableArray array];
    if (q.length) {
        for (NSString *k in @[@"void", @"glass", @"voidglass", @"настройки", @"твик"]) {
            if ([k hasPrefix:q]) {
                [res addObject:@{ @"name": @"Настройки VoidGlass", @"bid": @"voidglass.settings" }];
                break;
            }
        }
    }
    for (NSDictionary *a in _apps) {
        if (!q.length || [[a[@"name"] lowercaseString] containsString:q]) [res addObject:a];
        if (res.count >= 12) break;
    }

    CGFloat rowH = 56, gap = 6;
    NSInteger maxRows = MAX(1, (NSInteger)floor((_box.bounds.size.height + gap) / (rowH + gap)));
    NSInteger n = MIN((NSInteger)res.count, maxRows);
    _shown = [res subarrayWithRange:NSMakeRange(0, n)];

    for (NSInteger i = 0; i < n; i++) {
        NSDictionary *a = res[i];
        UIButton *row = [UIButton buttonWithType:UIButtonTypeCustom];
        row.frame = CGRectMake(0, i * (rowH + gap), _box.bounds.size.width, rowH);
        row.backgroundColor = [UIColor colorWithWhite:1 alpha:0.12];
        row.layer.cornerRadius = 16;
        row.layer.cornerCurve = kCACornerCurveContinuous;
        row.tag = i;
        [row addTarget:self action:@selector(rowTapped:) forControlEvents:UIControlEventTouchUpInside];

        UIImageView *icon = [[UIImageView alloc] initWithFrame:CGRectMake(10, 8, 40, 40)];
        icon.layer.cornerRadius = 10;
        icon.clipsToBounds = YES;
        icon.userInteractionEnabled = NO;
        UIImage *img = [a[@"bid"] isEqualToString:@"voidglass.settings"] ? nil : vgAppIcon(a[@"bid"]);
        if (img) icon.image = img;
        else {
            icon.backgroundColor = vgHex(0x4A7DFF);
            icon.contentMode = UIViewContentModeCenter;
            icon.tintColor = [UIColor whiteColor];
            icon.image = [UIImage systemImageNamed:@"drop.fill"];
        }
        [row addSubview:icon];

        UILabel *l = vgLabel(a[@"name"], 18, UIFontWeightMedium, [UIColor whiteColor]);
        l.frame = CGRectMake(62, 0, row.bounds.size.width - 76, rowH);
        l.userInteractionEnabled = NO;
        [row addSubview:l];
        [_box addSubview:row];
    }
    if (!n) {
        UILabel *e = vgLabel(@"Ничего не найдено", 17, UIFontWeightRegular, [UIColor colorWithWhite:1 alpha:0.6]);
        e.frame = CGRectMake(0, 10, _box.bounds.size.width, 30);
        [_box addSubview:e];
    }
}

- (void)typed:(NSString *)t { [_q appendString:t]; [self refresh]; }

- (void)backspace {
    if (!_q.length) return;
    NSRange r = [_q rangeOfComposedCharacterSequenceAtIndex:_q.length - 1];
    [_q deleteCharactersInRange:r];
    [self refresh];
}

- (void)open:(NSDictionary *)a {
    if ([a[@"bid"] isEqualToString:@"voidglass.settings"]) vgOpenURL(@"prefs:root=VoidGlass");
    else vgLaunchApp(a[@"bid"]);
    [self close];
}

- (void)rowTapped:(UIButton *)b { if (b.tag < (NSInteger)_shown.count) [self open:_shown[b.tag]]; }
- (void)go { if (_shown.count) [self open:_shown[0]]; }

- (void)close {
    [UIView animateWithDuration:0.18 animations:^{ self.alpha = 0; }
                     completion:^(BOOL f) { [self removeFromSuperview]; }];
}
@end

static void vgShowSearch(void) {
    id ic = vgSharedIconController();
    UIView *host = [ic isKindOfClass:[UIViewController class]] ? [(UIViewController *)ic view] : nil;
    if (!host) return;
    for (UIView *v in host.subviews) if ([v isKindOfClass:[VGSearchView class]]) return;
    VGSearchView *sv = [[VGSearchView alloc] initWithFrame:host.bounds];
    sv.alpha = 0;
    [host addSubview:sv];
    [UIView animateWithDuration:0.22 animations:^{ sv.alpha = 1; }];
}

// ---------- Siri ----------

static void vgOpenSiri(void) {
    Class c = NSClassFromString(@"SBAssistantController");
    SEL si = NSSelectorFromString(@"sharedInstance");
    id ac = (c && [c respondsToSelector:si]) ? ((id (*)(id, SEL))objc_msgSend)(c, si) : nil;
    SEL down = NSSelectorFromString(@"handleSiriButtonDownEventFromSource:activationEvent:");
    SEL up = NSSelectorFromString(@"handleSiriButtonUpEventFromSource:");
    if (ac && [ac respondsToSelector:down]) {
        ((void (*)(id, SEL, int, int))objc_msgSend)(ac, down, 1, 1);
        if ([ac respondsToSelector:up]) ((void (*)(id, SEL, int))objc_msgSend)(ac, up, 1);
    }
}

// ---------- Пилюля «Поиск» и кнопка Siri вместо точек страниц ----------

@interface VGPillView : VGPassView
@end

@implementation VGPillView {
    UIVisualEffectView *_search, *_cube;
}

- (UIVisualEffectView *)glassWithRadius:(CGFloat)r {
    UIVisualEffectView *g = [[UIVisualEffectView alloc] initWithEffect:
        [UIBlurEffect effectWithStyle:UIBlurEffectStyleSystemUltraThinMaterialDark]];
    g.clipsToBounds = YES;
    g.layer.cornerRadius = r;
    g.layer.cornerCurve = kCACornerCurveContinuous;
    [self addSubview:g];
    return g;
}

- (instancetype)initWithFrame:(CGRect)f {
    if ((self = [super initWithFrame:f])) {
        UIImageSymbolConfiguration *cfg =
            [UIImageSymbolConfiguration configurationWithPointSize:15 weight:UIImageSymbolWeightMedium];

        _search = [self glassWithRadius:17];
        UIImageView *mag = [[UIImageView alloc] initWithImage:
            [UIImage systemImageNamed:@"magnifyingglass" withConfiguration:cfg]];
        mag.tintColor = [UIColor whiteColor];
        mag.frame = CGRectMake(14, 7, 20, 20);
        [_search.contentView addSubview:mag];
        UILabel *l = vgLabel(@"Поиск", 16, UIFontWeightMedium, [UIColor whiteColor]);
        l.frame = CGRectMake(40, 0, 80, 34);
        [_search.contentView addSubview:l];
        UIButton *sb = [UIButton buttonWithType:UIButtonTypeCustom];
        sb.frame = CGRectMake(0, 0, 124, 34);
        [sb addTarget:self action:@selector(searchTap) forControlEvents:UIControlEventTouchUpInside];
        [_search.contentView addSubview:sb];

        _cube = [self glassWithRadius:17];
        UIImage *cubeImg = [UIImage systemImageNamed:@"cube" withConfiguration:cfg]
                        ?: [UIImage systemImageNamed:@"cube.transparent" withConfiguration:cfg];
        UIButton *cb = [UIButton buttonWithType:UIButtonTypeCustom];
        cb.frame = CGRectMake(0, 0, 34, 34);
        [cb setImage:cubeImg forState:UIControlStateNormal];
        cb.tintColor = [UIColor whiteColor];
        [cb addTarget:self action:@selector(cubeTap) forControlEvents:UIControlEventTouchUpInside];
        [_cube.contentView addSubview:cb];

        vgGlintA(_search.contentView, kGlintTag, YES, 17, CGRectMake(0, 0, 124, 34), YES);
        vgGlintA(_cube.contentView, kGlintTag, YES, 17, CGRectMake(0, 0, 34, 34), YES);
    }
    return self;
}

- (void)layoutSubviews {
    [super layoutSubviews];
    CGFloat total = 124 + 10 + 34;
    CGFloat x0 = (self.bounds.size.width - total) / 2;
    _search.frame = CGRectMake(x0, 0, 124, 34);
    _cube.frame = CGRectMake(x0 + 134, 0, 34, 34);
}

- (void)searchTap { vgShowSearch(); }
- (void)cubeTap { vgOpenSiri(); }
@end

static VGPillView *gPill = nil;
static BOOL gDotsHidden = NO;
static __weak UIView *gDots = nil;

static UIView *vgFindDots(UIView *v) {
    NSString *n = NSStringFromClass([v class]);
    if ([v isKindOfClass:[UIPageControl class]] || [n containsString:@"PageControl"]) return v;
    for (UIView *s in v.subviews) {
        UIView *r = vgFindDots(s);
        if (r) return r;
    }
    return nil;
}

static void vgUpdatePill(void) {
    id ic = vgSharedIconController();
    UIView *host = [ic isKindOfClass:[UIViewController class]] ? [(UIViewController *)ic view] : nil;
    if (!host) return;

    if (!gDots || !gDots.window) gDots = vgFindDots(host);
    BOOL show = gSearchPill && !gPanelShown && gDockView.window;

    if (!show) {
        gPill.hidden = YES;
        if (gDotsHidden) { gDots.alpha = 1; gDotsHidden = NO; }
        return;
    }
    if (!gPill) gPill = [[VGPillView alloc] init];
    if (gPill.superview != host) [host addSubview:gPill];
    UIView *dock = gDockView;
    CGRect dr = [host convertRect:dock.bounds fromView:dock];
    gPill.frame = CGRectMake(0, CGRectGetMinY(dr) - 8 - 34, host.bounds.size.width, 34);
    gPill.hidden = NO;
    [host bringSubviewToFront:gPill];
    if (gDots && gDots.alpha != 0) gDots.alpha = 0;
    gDotsHidden = YES;
}

// ---------- Приветствие и «Что нового» ----------

static const NSInteger kWelcomeTag = 0x56475E01;

static UIView *vgNewsRow(NSString *sym, uint32_t color, NSString *title, NSString *sub) {
    UIView *box = [[UIView alloc] init];
    box.backgroundColor = vgHex(color);
    box.layer.cornerRadius = 13;
    box.layer.cornerCurve = kCACornerCurveContinuous;
    [box.widthAnchor constraintEqualToConstant:44].active = YES;
    [box.heightAnchor constraintEqualToConstant:44].active = YES;
    UIImageSymbolConfiguration *cfg =
        [UIImageSymbolConfiguration configurationWithPointSize:22 weight:UIImageSymbolWeightMedium];
    UIImageView *iv = [[UIImageView alloc] initWithImage:[UIImage systemImageNamed:sym withConfiguration:cfg]];
    iv.tintColor = [UIColor whiteColor];
    iv.contentMode = UIViewContentModeCenter;
    iv.frame = CGRectMake(0, 0, 44, 44);
    [box addSubview:iv];

    UILabel *t = vgLabel(title, 17, UIFontWeightSemibold, [UIColor whiteColor]);
    UILabel *s = vgLabel(sub, 14, UIFontWeightRegular, vgHex(0xBDBDC7));
    s.numberOfLines = 0;
    UIStackView *labels = [[UIStackView alloc] initWithArrangedSubviews:@[t, s]];
    labels.axis = UILayoutConstraintAxisVertical;
    labels.spacing = 2;

    UIStackView *row = [[UIStackView alloc] initWithArrangedSubviews:@[box, labels]];
    row.axis = UILayoutConstraintAxisHorizontal;
    row.alignment = UIStackViewAlignmentCenter;
    row.spacing = 14;
    return row;
}

@interface VGWelcomeView : UIView
- (instancetype)initWithFrame:(CGRect)f first:(BOOL)first;
@end

@implementation VGWelcomeView {
    UIView *_welcome, *_news, *_logo;
    UIButton *_next;
}

- (UIButton *)blueButton:(NSString *)title action:(SEL)a {
    UIButton *b = [UIButton buttonWithType:UIButtonTypeCustom];
    [b setTitle:title forState:UIControlStateNormal];
    [b setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    b.titleLabel.font = [UIFont systemFontOfSize:18 weight:UIFontWeightSemibold];
    b.backgroundColor = vgHex(0x0A84FF);
    b.layer.cornerRadius = 27;
    b.layer.cornerCurve = kCACornerCurveContinuous;
    b.translatesAutoresizingMaskIntoConstraints = NO;
    [b addTarget:self action:a forControlEvents:UIControlEventTouchUpInside];
    return b;
}

- (instancetype)initWithFrame:(CGRect)f first:(BOOL)first {
    if ((self = [super initWithFrame:f])) {
        self.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;

        UIVisualEffectView *bg = [[UIVisualEffectView alloc] initWithEffect:
            [UIBlurEffect effectWithStyle:UIBlurEffectStyleSystemThickMaterialDark]];
        bg.frame = self.bounds;
        bg.autoresizingMask = self.autoresizingMask;
        [self addSubview:bg];
        UIView *tint = [[UIView alloc] initWithFrame:self.bounds];
        tint.backgroundColor = [UIColor colorWithRed:0.03 green:0.05 blue:0.12 alpha:0.5];
        tint.autoresizingMask = self.autoresizingMask;
        [self addSubview:tint];

        // ----- Приветствие -----
        _welcome = [[UIView alloc] initWithFrame:self.bounds];
        _welcome.autoresizingMask = self.autoresizingMask;
        [self addSubview:_welcome];

        _logo = [[UIView alloc] init];
        _logo.backgroundColor = vgHex(0x4A7DFF);
        _logo.layer.cornerRadius = 34;
        _logo.layer.cornerCurve = kCACornerCurveContinuous;
        UIImageSymbolConfiguration *cfg =
            [UIImageSymbolConfiguration configurationWithPointSize:56 weight:UIImageSymbolWeightMedium];
        UIImageView *drop = [[UIImageView alloc] initWithImage:
            [UIImage systemImageNamed:@"drop.fill" withConfiguration:cfg]];
        drop.tintColor = [UIColor whiteColor];
        drop.contentMode = UIViewContentModeCenter;
        drop.frame = CGRectMake(0, 0, 120, 120);
        [_logo addSubview:drop];
        [_logo.widthAnchor constraintEqualToConstant:120].active = YES;
        [_logo.heightAnchor constraintEqualToConstant:120].active = YES;

        UILabel *title = vgLabel(first ? @"Добро пожаловать\nв VoidGlass" : @"VoidGlass обновлён",
                                 32, UIFontWeightBold, [UIColor whiteColor]);
        title.numberOfLines = 0;
        title.textAlignment = NSTextAlignmentCenter;
        UILabel *sub = vgLabel([NSString stringWithFormat:@"Версия %@", VG_VERSION],
                               17, UIFontWeightMedium, vgHex(0xBDBDC7));

        UIStackView *box = [[UIStackView alloc] initWithArrangedSubviews:@[_logo, title, sub]];
        box.axis = UILayoutConstraintAxisVertical;
        box.alignment = UIStackViewAlignmentCenter;
        box.spacing = 18;
        box.translatesAutoresizingMaskIntoConstraints = NO;
        [_welcome addSubview:box];

        _next = [self blueButton:@"Далее" action:@selector(nextTapped)];
        [_welcome addSubview:_next];
        [NSLayoutConstraint activateConstraints:@[
            [box.centerXAnchor constraintEqualToAnchor:_welcome.centerXAnchor],
            [box.centerYAnchor constraintEqualToAnchor:_welcome.centerYAnchor constant:-40],
            [box.leadingAnchor constraintGreaterThanOrEqualToAnchor:_welcome.leadingAnchor constant:24],
            [_next.leadingAnchor constraintEqualToAnchor:_welcome.leadingAnchor constant:32],
            [_next.trailingAnchor constraintEqualToAnchor:_welcome.trailingAnchor constant:-32],
            [_next.bottomAnchor constraintEqualToAnchor:_welcome.safeAreaLayoutGuide.bottomAnchor constant:-24],
            [_next.heightAnchor constraintEqualToConstant:54],
        ]];

        // ----- Что нового -----
        _news = [[UIView alloc] initWithFrame:self.bounds];
        _news.autoresizingMask = self.autoresizingMask;
        _news.alpha = 0;
        [self addSubview:_news];

        UILabel *nt = vgLabel(@"Что нового", 34, UIFontWeightBold, [UIColor whiteColor]);
        UILabel *ns = vgLabel([NSString stringWithFormat:@"VoidGlass %@", VG_VERSION],
                              16, UIFontWeightMedium, vgHex(0xBDBDC7));
        UIStackView *head = [[UIStackView alloc] initWithArrangedSubviews:@[nt, ns]];
        head.axis = UILayoutConstraintAxisVertical;
        head.spacing = 2;
        head.translatesAutoresizingMaskIntoConstraints = NO;
        [_news addSubview:head];

        NSArray *items = @[
            @[@"wand.and.stars", @0x7B61FF, @"Анимации открытия", @"Размытие, волны или свечение вокруг иконки"],
            @[@"square.stack.3d.down.right.fill", @0x4A7DFF, @"Эффекты листания", @"Масштаб, карусель и веер для страниц"],
            @[@"hand.tap.fill", @0xE0A030, @"Пружинка и рябь", @"Иконки «нажимаются», а фон отзывается на касание"],
            @[@"slider.horizontal.3", @0x2DA57A, @"Больше настроек экрана", @"Скругление, прозрачность, скрытый док, профили"],
            @[@"hourglass", @0xE5533D, @"Экран «Скоро»", @"Планы на версию 1.0 прямо в настройках"],
        ];
        UIStackView *rows = [[UIStackView alloc] init];
        rows.axis = UILayoutConstraintAxisVertical;
        rows.spacing = 18;
        rows.translatesAutoresizingMaskIntoConstraints = NO;
        for (NSArray *it in items) {
            [rows addArrangedSubview:vgNewsRow(it[0], [it[1] unsignedIntValue], it[2], it[3])];
        }
        UIScrollView *sc = [[UIScrollView alloc] init];
        sc.translatesAutoresizingMaskIntoConstraints = NO;
        [sc addSubview:rows];
        [_news addSubview:sc];

        UIButton *done = [self blueButton:@"Закрыть" action:@selector(doneTapped)];
        [_news addSubview:done];

        [NSLayoutConstraint activateConstraints:@[
            [head.topAnchor constraintEqualToAnchor:_news.safeAreaLayoutGuide.topAnchor constant:28],
            [head.leadingAnchor constraintEqualToAnchor:_news.leadingAnchor constant:28],
            [sc.topAnchor constraintEqualToAnchor:head.bottomAnchor constant:22],
            [sc.leadingAnchor constraintEqualToAnchor:_news.leadingAnchor],
            [sc.trailingAnchor constraintEqualToAnchor:_news.trailingAnchor],
            [sc.bottomAnchor constraintEqualToAnchor:done.topAnchor constant:-16],
            [rows.topAnchor constraintEqualToAnchor:sc.contentLayoutGuide.topAnchor],
            [rows.bottomAnchor constraintEqualToAnchor:sc.contentLayoutGuide.bottomAnchor],
            [rows.leadingAnchor constraintEqualToAnchor:sc.frameLayoutGuide.leadingAnchor constant:28],
            [rows.trailingAnchor constraintEqualToAnchor:sc.frameLayoutGuide.trailingAnchor constant:-28],
            [done.leadingAnchor constraintEqualToAnchor:_news.leadingAnchor constant:32],
            [done.trailingAnchor constraintEqualToAnchor:_news.trailingAnchor constant:-32],
            [done.bottomAnchor constraintEqualToAnchor:_news.safeAreaLayoutGuide.bottomAnchor constant:-24],
            [done.heightAnchor constraintEqualToConstant:54],
        ]];

        // Появление приветствия
        _logo.transform = CGAffineTransformMakeScale(0.5, 0.5);
        _logo.alpha = 0;
        [UIView animateWithDuration:0.7 delay:0.1 usingSpringWithDamping:0.6 initialSpringVelocity:0.5
                            options:0 animations:^{
            self->_logo.transform = CGAffineTransformIdentity;
            self->_logo.alpha = 1;
        } completion:nil];
    }
    return self;
}

// Синяя волна растекается от кнопки по экрану, потом открывается «Что нового»
- (void)nextTapped {
    _next.userInteractionEnabled = NO;
    CGPoint c = [self convertPoint:_next.center fromView:_welcome];
    UIView *wave = [[UIView alloc] initWithFrame:CGRectMake(0, 0, 40, 40)];
    wave.center = c;
    wave.backgroundColor = vgHex(0x0A84FF);
    wave.layer.cornerRadius = 20;
    wave.userInteractionEnabled = NO;
    [self insertSubview:wave belowSubview:_news];

    CGFloat S = 2.2 * hypot(self.bounds.size.width, self.bounds.size.height) / 40.0;

    [UIView animateWithDuration:0.3 animations:^{
        self->_logo.transform = CGAffineTransformMakeScale(1.3, 1.3);
    }];
    [UIView animateWithDuration:0.6 delay:0 options:UIViewAnimationOptionCurveEaseIn animations:^{
        wave.transform = CGAffineTransformMakeScale(S, S);
    } completion:^(BOOL f) {
        self->_welcome.alpha = 0;
        self->_news.transform = CGAffineTransformMakeScale(0.94, 0.94);
        [UIView animateWithDuration:0.55 delay:0 usingSpringWithDamping:0.85 initialSpringVelocity:0.4
                            options:0 animations:^{
            self->_news.alpha = 1;
            self->_news.transform = CGAffineTransformIdentity;
            wave.alpha = 0;
        } completion:^(BOOL f2) { [wave removeFromSuperview]; }];
    }];
}

- (void)doneTapped {
    [vgDefs() setObject:VG_VERSION forKey:@"seenVersion"];
    [UIView animateWithDuration:0.25 animations:^{
        self.alpha = 0;
        self.transform = CGAffineTransformMakeScale(1.05, 1.05);
    } completion:^(BOOL f) { [self removeFromSuperview]; }];
}
@end

static void vgShowWelcome(BOOL force) {
    id ic = vgSharedIconController();
    UIView *host = [ic isKindOfClass:[UIViewController class]] ? [(UIViewController *)ic view] : nil;
    if (!host || [host viewWithTag:kWelcomeTag]) return;
    NSString *seen = [vgDefs() stringForKey:@"seenVersion"];
    if (!force && [seen isEqualToString:VG_VERSION]) return;
    VGWelcomeView *w = [[VGWelcomeView alloc] initWithFrame:host.bounds first:(seen == nil && !force)];
    w.tag = kWelcomeTag;
    w.alpha = 0;
    [host addSubview:w];
    [UIView animateWithDuration:0.3 animations:^{ w.alpha = 1; }];
}

static BOOL gWelcomeChecked = NO;
static void vgMaybeWelcome(void) {
    if (gWelcomeChecked) return;
    gWelcomeChecked = YES;
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(2.0 * NSEC_PER_SEC)),
                   dispatch_get_main_queue(), ^{ vgShowWelcome(NO); });
}

static void welcomeNote(CFNotificationCenterRef c, void *o, CFStringRef n,
                        const void *obj, CFDictionaryRef u) {
    dispatch_async(dispatch_get_main_queue(), ^{ vgShowWelcome(YES); });
}

// ---------- Анимации: пружинка, открытие приложений, рябь ----------

static void vgPress(UIView *iconView, BOOL down) {
    if (!gPressAnim) return;
    UIView *iv = vgValue(iconView, @"iconImageView");
    if (![iv isKindOfClass:[UIView class]]) return;
    CGFloat s = vgBaseScale() * (down ? 0.88 : 1.0);
    [UIView animateWithDuration:(down ? 0.12 : 0.45) delay:0
         usingSpringWithDamping:(down ? 1.0 : 0.45) initialSpringVelocity:0.8
                        options:(UIViewAnimationOptionAllowUserInteraction | UIViewAnimationOptionBeginFromCurrentState)
                     animations:^{ iv.transform = CGAffineTransformMakeScale(s, s); } completion:nil];
}

static void vgLaunchFx(UIView *iconView) {
    if (gLaunchAnim == 0) return;
    UIView *iv = vgValue(iconView, @"iconImageView");
    if (![iv isKindOfClass:[UIView class]]) iv = iconView;
    id ic = vgSharedIconController();
    UIView *host = [ic isKindOfClass:[UIViewController class]] ? [(UIViewController *)ic view] : nil;
    if (!host || !iv.window) return;

    CGRect r = [host convertRect:iv.bounds fromView:iv];
    CGPoint c = CGPointMake(CGRectGetMidX(r), CGRectGetMidY(r));
    CGFloat r0 = MAX(r.size.width, 40) / 2.0;
    CGFloat maxR = hypot(host.bounds.size.width, host.bounds.size.height);
    UIColor *tint = [UIColor colorWithHue:gHue saturation:0.6 brightness:1 alpha:1];

    if (gLaunchAnim == 1) {
        UIVisualEffect *eff = vgGlassEffect() ?: [UIBlurEffect effectWithStyle:UIBlurEffectStyleSystemMaterialDark];
        UIVisualEffectView *v = [[UIVisualEffectView alloc] initWithEffect:eff];
        v.frame = CGRectMake(0, 0, r0 * 2, r0 * 2);
        v.center = c;
        v.clipsToBounds = YES;
        v.layer.cornerRadius = r0;
        v.userInteractionEnabled = NO;
        [host addSubview:v];
        CGFloat k = (maxR * 2.0) / (r0 * 2.0);
        [UIView animateWithDuration:0.6 delay:0 options:UIViewAnimationOptionCurveEaseOut
                         animations:^{ v.transform = CGAffineTransformMakeScale(k, k); } completion:nil];
        [UIView animateWithDuration:0.3 delay:0.32 options:0
                         animations:^{ v.alpha = 0; }
                         completion:^(BOOL f) { [v removeFromSuperview]; }];
    } else if (gLaunchAnim == 2) {
        for (int i = 0; i < 3; i++) {
            CAShapeLayer *l = [CAShapeLayer layer];
            l.fillColor = nil;
            l.strokeColor = [UIColor colorWithWhite:1 alpha:0.75].CGColor;
            l.lineWidth = 3 - i * 0.7;
            UIBezierPath *p0 = [UIBezierPath bezierPathWithArcCenter:c radius:r0 startAngle:0 endAngle:2 * M_PI clockwise:YES];
            UIBezierPath *p1 = [UIBezierPath bezierPathWithArcCenter:c radius:maxR * 0.7 startAngle:0 endAngle:2 * M_PI clockwise:YES];
            l.path = p0.CGPath;
            l.opacity = 0;
            [host.layer addSublayer:l];

            CABasicAnimation *pa = [CABasicAnimation animationWithKeyPath:@"path"];
            pa.fromValue = (id)p0.CGPath; pa.toValue = (id)p1.CGPath;
            CABasicAnimation *oa = [CABasicAnimation animationWithKeyPath:@"opacity"];
            oa.fromValue = @0.9; oa.toValue = @0.0;
            CAAnimationGroup *g = [CAAnimationGroup animation];
            g.animations = @[pa, oa];
            g.duration = 0.75 + i * 0.1;
            g.beginTime = CACurrentMediaTime() + i * 0.09;
            g.fillMode = kCAFillModeBackwards;
            g.timingFunction = [CAMediaTimingFunction functionWithName:kCAMediaTimingFunctionEaseOut];
            [CATransaction begin];
            [CATransaction setCompletionBlock:^{ [l removeFromSuperlayer]; }];
            [l addAnimation:g forKey:@"vgring"];
            [CATransaction commit];
        }
    } else {
        CAGradientLayer *gl = [CAGradientLayer layer];
        gl.type = kCAGradientLayerRadial;
        gl.startPoint = CGPointMake(0.5, 0.5);
        gl.endPoint = CGPointMake(1.0, 1.0);
        gl.colors = @[ (id)[tint colorWithAlphaComponent:0.95].CGColor,
                       (id)[tint colorWithAlphaComponent:0.35].CGColor,
                       (id)[tint colorWithAlphaComponent:0.0].CGColor ];
        gl.locations = @[@0, @0.5, @1];
        gl.bounds = CGRectMake(0, 0, r0 * 2, r0 * 2);
        gl.position = c;
        gl.opacity = 0;
        [host.layer addSublayer:gl];
        CGFloat k = (maxR * 1.2) / r0;
        CABasicAnimation *sa = [CABasicAnimation animationWithKeyPath:@"transform.scale"];
        sa.fromValue = @1.0; sa.toValue = @(k);
        CABasicAnimation *oa = [CABasicAnimation animationWithKeyPath:@"opacity"];
        oa.fromValue = @0.9; oa.toValue = @0.0;
        CAAnimationGroup *g = [CAAnimationGroup animation];
        g.animations = @[sa, oa];
        g.duration = 0.7;
        g.timingFunction = [CAMediaTimingFunction functionWithName:kCAMediaTimingFunctionEaseOut];
        [CATransaction begin];
        [CATransaction setCompletionBlock:^{ [gl removeFromSuperlayer]; }];
        [gl addAnimation:g forKey:@"vgglow"];
        [CATransaction commit];
    }
}

static void vgRipple(UIView *v, CGPoint p) {
    for (int i = 0; i < 2; i++) {
        CAShapeLayer *l = [CAShapeLayer layer];
        l.fillColor = nil;
        l.strokeColor = [UIColor colorWithWhite:1 alpha:0.7].CGColor;
        l.lineWidth = 2;
        UIBezierPath *p0 = [UIBezierPath bezierPathWithArcCenter:p radius:6 startAngle:0 endAngle:2 * M_PI clockwise:YES];
        UIBezierPath *p1 = [UIBezierPath bezierPathWithArcCenter:p radius:70 + i * 36 startAngle:0 endAngle:2 * M_PI clockwise:YES];
        l.path = p0.CGPath;
        l.opacity = 0;
        [v.layer addSublayer:l];
        CABasicAnimation *pa = [CABasicAnimation animationWithKeyPath:@"path"];
        pa.fromValue = (id)p0.CGPath; pa.toValue = (id)p1.CGPath;
        CABasicAnimation *oa = [CABasicAnimation animationWithKeyPath:@"opacity"];
        oa.fromValue = @0.8; oa.toValue = @0.0;
        CAAnimationGroup *g = [CAAnimationGroup animation];
        g.animations = @[pa, oa];
        g.duration = 0.7 + i * 0.15;
        g.beginTime = CACurrentMediaTime() + i * 0.1;
        g.fillMode = kCAFillModeBackwards;
        g.timingFunction = [CAMediaTimingFunction functionWithName:kCAMediaTimingFunctionEaseOut];
        [CATransaction begin];
        [CATransaction setCompletionBlock:^{ [l removeFromSuperlayer]; }];
        [l addAnimation:g forKey:@"vgrip"];
        [CATransaction commit];
    }
}

%hook SBIconView
- (void)touchesBegan:(NSSet *)t withEvent:(UIEvent *)e {
    %orig;
    gTouchDown = CACurrentMediaTime();
    if (!gPanelShown) vgPress(self, YES);
}
- (void)touchesEnded:(NSSet *)t withEvent:(UIEvent *)e {
    %orig;
    vgPress(self, NO);
    UITouch *tt = [t anyObject];
    if (gPanelShown || !tt) return;
    if (!CGRectContainsPoint(self.bounds, [tt locationInView:self])) return;
    if (CACurrentMediaTime() - gTouchDown > 0.45) return;
    Class folderCls = NSClassFromString(@"SBFolderIconView");
    if (folderCls && [self isKindOfClass:folderCls]) return;
    vgLaunchFx(self);
}
- (void)touchesCancelled:(NSSet *)t withEvent:(UIEvent *)e {
    %orig;
    vgPress(self, NO);
}
%end

%hook SBIconListView
- (void)touchesBegan:(NSSet *)touches withEvent:(UIEvent *)e {
    %orig;
    if (!gRipple || gPanelShown) return;
    UITouch *t = [touches anyObject];
    if (t.view == self) vgRipple(self, [t locationInView:self]);
}
%end

%hook SBHIconManager
- (void)setEditing:(BOOL)e { %orig; vgRequestEditing(e); }
%end

%hook SBIconController
- (void)setIsEditing:(BOOL)e { %orig; vgRequestEditing(e); }
- (void)viewDidLayoutSubviews { %orig; vgApplyBackground(); vgUpdatePill(); vgMaybeWelcome(); }
%end

%hook SBFolderView
- (void)setEditing:(BOOL)e animated:(BOOL)a { %orig; vgRequestEditing(e); }
%end

%hook SBIconListView
- (void)setEditing:(BOOL)e animated:(BOOL)a { %orig; vgRequestEditing(e); }
%end

// ---------- Настройки ----------

static void prefsChanged(CFNotificationCenterRef c, void *o, CFStringRef n,
                         const void *obj, CFDictionaryRef u) {
    dispatch_async(dispatch_get_main_queue(), ^{
        loadPrefs();
        vgApplyBackground();
        vgRelayoutAll();   // изменения применяются сразу, без респринга
        vgUpdatePill();
    });
}

%ctor {
    loadPrefs();
    CFNotificationCenterAddObserver(CFNotificationCenterGetDarwinNotifyCenter(),
        NULL, prefsChanged, CFSTR(PREFS_NOTE), NULL,
        CFNotificationSuspensionBehaviorCoalesce);
    dispatch_async(dispatch_get_main_queue(), ^{
        [NSTimer scheduledTimerWithTimeInterval:0.35 repeats:YES block:^(NSTimer *t) { vgPoll(); }];
    });
    CFNotificationCenterAddObserver(CFNotificationCenterGetDarwinNotifyCenter(),
        NULL, welcomeNote, CFSTR(WELCOME_NOTE), NULL,
        CFNotificationSuspensionBehaviorDeliverImmediately);
}
