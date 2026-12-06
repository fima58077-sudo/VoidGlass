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

static const NSInteger kDockTag   = 0x564F4944;
static const NSInteger kGrayTag   = 0x56475401;
static const NSInteger kTintTag   = 0x56475402;
static const NSInteger kGlintTag  = 0x56475410;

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

static __weak UIView *gDockView = nil;

static void loadPrefs(void) {
    NSUserDefaults *d = [[NSUserDefaults alloc] initWithSuiteName:PREFS_ID];
    [d registerDefaults:@{
        @"iconStyle": @3, @"iconSize": @1, @"blurLevel": @0,
        @"hideLabels": @YES, @"glassDock": @YES,
        @"editPanel": @YES, @"glintEnabled": @YES, @"folderGlass": @YES,
        @"ccGlass": @YES, @"volumeGlass": @YES,
        @"lockGlass": @YES, @"lockClock": @YES, @"lockFont": @NO, @"lockWeight": @0.3,
        @"hue": @0.6, @"brightness": @0.65, @"glintStrength": @0.7,
        @"bgMode": @0, @"bgPreset": @0, @"bgHue": @0.6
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

static id vgValue(id obj, NSString *key) {
    @try { return [obj valueForKey:key]; }
    @catch (__unused NSException *e) { return nil; }
}

// ---------- «Жидкое стекло»: блик + светящаяся кромка ----------

@interface VGGlintView : UIView
@property (nonatomic) CGFloat radius;
@property (nonatomic) CGFloat strength;
@end

@implementation VGGlintView {
    CAGradientLayer *_sheen;
    CAGradientLayer *_border;
    CAShapeLayer *_mask;
}

- (instancetype)initWithFrame:(CGRect)f {
    if ((self = [super initWithFrame:f])) {
        self.userInteractionEnabled = NO;
        _radius = 20; _strength = 0.7;

        _sheen = [CAGradientLayer layer];
        _sheen.startPoint = CGPointMake(0.2, 0);
        _sheen.endPoint = CGPointMake(0.8, 1);
        _sheen.locations = @[@0, @0.45, @1];
        _sheen.masksToBounds = YES;
        [self.layer addSublayer:_sheen];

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
    _sheen.frame = self.bounds;
    _sheen.cornerRadius = self.radius;
    _sheen.colors = @[ (id)[w colorWithAlphaComponent:0.30 * s].CGColor,
                       (id)[w colorWithAlphaComponent:0.07 * s].CGColor,
                       (id)[w colorWithAlphaComponent:0.0].CGColor ];
    _border.frame = self.bounds;
    _border.colors = @[ (id)[w colorWithAlphaComponent:0.95 * s].CGColor,
                        (id)[w colorWithAlphaComponent:0.06].CGColor,
                        (id)[w colorWithAlphaComponent:0.50 * s].CGColor ];
    CGRect r = CGRectInset(self.bounds, 0.6, 0.6);
    _mask.frame = self.bounds;
    _mask.path = [UIBezierPath bezierPathWithRoundedRect:r
                                            cornerRadius:MAX(self.radius - 0.6, 0)].CGPath;
}
@end

static void vgGlint(UIView *host, NSInteger tag, BOOL on, CGFloat radius, CGRect frame) {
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
    [g setNeedsLayout];
    [host bringSubviewToFront:g];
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
    ov.layer.cornerRadius = host.bounds.size.width * 0.2237;
    ov.backgroundColor = color;
}

%hook SBIconView

- (void)layoutSubviews {
    %orig;

    UIView *label = vgValue(self, @"labelView");
    if ([label isKindOfClass:[UIView class]]) label.hidden = gHideLabels;

    UIView *iv = vgValue(self, @"iconImageView");
    if (![iv isKindOfClass:[UIView class]]) return;
    CGFloat radius = iv.bounds.size.width * 0.2237;

    // Размер иконок (визуальное масштабирование)
    static const CGFloat scales[4] = { 0.85, 1.0, 1.12, 1.22 };
    CGFloat sc = scales[MAX(0, MIN(3, gIconSize))];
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
    iv.alpha = (gIconStyle == 2) ? 0.6 : 1.0;
    vgGlint(iv, kGlintTag, gGlint, radius, iv.bounds);
}

%end

// ---------- Стеклянный док ----------

%hook SBDockView

- (void)layoutSubviews {
    %orig;
    gDockView = self;

    // Системная подложка дока перекрывает наше стекло, поэтому прячем её
    UIView *bg = vgValue(self, @"backgroundView");
    if ([bg isKindOfClass:[UIView class]]) bg.hidden = gGlassDock;

    UIVisualEffectView *glass = (UIVisualEffectView *)[self viewWithTag:kDockTag];
    if (!gGlassDock) { [glass removeFromSuperview]; return; }

    if (!glass) {
        UIBlurEffect *blur = [UIBlurEffect effectWithStyle:vgBlurStyle()];
        glass = [[UIVisualEffectView alloc] initWithEffect:blur];
        glass.tag = kDockTag;
        glass.userInteractionEnabled = NO;
        glass.clipsToBounds = YES;
        glass.layer.cornerCurve = kCACornerCurveContinuous;
        glass.layer.cornerRadius = 32;
        [self insertSubview:glass atIndex:0];
    }
    NSString *lvl = [NSString stringWithFormat:@"b%ld", (long)gBlurLevel];
    if (![glass.accessibilityIdentifier isEqualToString:lvl]) {
        glass.effect = [UIBlurEffect effectWithStyle:vgBlurStyle()];
        glass.accessibilityIdentifier = lvl;
    }
    glass.frame = CGRectInset(self.bounds, 10, 6);
    vgGlint(glass.contentView, kGlintTag, gGlint, 32, glass.contentView.bounds);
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
    vgGlint(self.contentView, kGlintTag, YES, 30, self.contentView.bounds);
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
        vgGlint(circle.contentView, kGlintTag, YES, 32, CGRectMake(0, 0, 64, 64));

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

%hook SBHIconManager
- (void)setEditing:(BOOL)e { %orig; vgRequestEditing(e); }
%end

%hook SBIconController
- (void)setIsEditing:(BOOL)e { %orig; vgRequestEditing(e); }
- (void)viewDidLayoutSubviews { %orig; vgApplyBackground(); }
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
}
