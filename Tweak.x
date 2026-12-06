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

static BOOL    gTint        = YES;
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

static __weak UIView *gDockView = nil;

static void loadPrefs(void) {
    NSUserDefaults *d = [[NSUserDefaults alloc] initWithSuiteName:PREFS_ID];
    [d registerDefaults:@{
        @"tintEnabled": @YES, @"hideLabels": @YES, @"glassDock": @YES,
        @"editPanel": @YES, @"glintEnabled": @YES, @"folderGlass": @YES,
        @"ccGlass": @YES, @"lockGlass": @YES, @"lockClock": @YES,
        @"hue": @0.6, @"brightness": @0.65, @"glintStrength": @0.7
    }];
    gTint        = [d boolForKey:@"tintEnabled"];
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

    Class folderCls = NSClassFromString(@"SBFolderIconView");
    if (folderCls && [self isKindOfClass:folderCls]) {
        vgGlint(iv, kGlintTag, gFolderGlass, radius, iv.bounds);
        return;
    }

    UIColor *tint = [UIColor colorWithHue:gHue saturation:0.7 brightness:gBright alpha:1.0];
    vgOverlay(iv, kGrayTag, gTint, [UIColor colorWithWhite:0.5 alpha:1.0], @"colorBlendMode");
    vgOverlay(iv, kTintTag, gTint, tint, @"multiplyBlendMode");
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
        UIBlurEffect *blur = [UIBlurEffect effectWithStyle:UIBlurEffectStyleSystemUltraThinMaterial];
        glass = [[UIVisualEffectView alloc] initWithEffect:blur];
        glass.tag = kDockTag;
        glass.userInteractionEnabled = NO;
        glass.clipsToBounds = YES;
        glass.layer.cornerCurve = kCACornerCurveContinuous;
        glass.layer.cornerRadius = 32;
        [self insertSubview:glass atIndex:0];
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
    if (!gLockClock) return;
    UIColor *c = [UIColor colorWithHue:gHue saturation:0.30 brightness:1.0 alpha:1.0];
    vgTextColor(vgValue(self, @"timeLabel"), c);
    vgTextColor(vgValue(self, @"dateSubtitleView"), c);
}
%end

// ---------- Нижняя панель в режиме редактирования ----------

static void vgOpenURL(NSString *s) {
    NSURL *u = [NSURL URLWithString:s];
    UIApplication *app = [UIApplication sharedApplication];
    if (u && [app respondsToSelector:@selector(openURL:options:completionHandler:)]) {
        [app openURL:u options:@{} completionHandler:nil];
    }
}

static void vgGoHomePage(void) {
    Class c = NSClassFromString(@"SBIconController");
    id ic = [c respondsToSelector:@selector(sharedInstance)]
                ? [c performSelector:@selector(sharedInstance)] : nil;
    SEL sel = NSSelectorFromString(@"scrollToIconListAtIndex:animate:");
    if (ic && [ic respondsToSelector:sel]) {
        ((void (*)(id, SEL, NSInteger, BOOL))objc_msgSend)(ic, sel, 0, YES);
    }
}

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

- (void)tapped:(UIButton *)b {
    switch (b.tag) {
        case 0: vgOpenURL(@"prefs:root=Wallpaper"); break;
        case 1: vgGoHomePage(); break;
        case 2: /* Виджеты: пока заглушка */ break;
        case 3: vgOpenURL(@"prefs:root=VoidGlass"); break;
    }
}

@end

static VGPassWindow *gPanelWindow = nil;
static BOOL gPanelShown = NO;
static BOOL gWantEditing = NO;

static void vgSetEditing(BOOL editing) {
    if (!gEditPanel) editing = NO;
    if (editing == gPanelShown) return;
    gPanelShown = editing;

    if (editing) {
        if (!gPanelWindow) {
            gPanelWindow = [[VGPassWindow alloc] initWithFrame:[UIScreen mainScreen].bounds];
            gPanelWindow.windowLevel = UIWindowLevelNormal + 100;
            gPanelWindow.backgroundColor = [UIColor clearColor];
            gPanelWindow.rootViewController = [[VGPanelController alloc] init];
        }
        gPanelWindow.alpha = 0;
        gPanelWindow.hidden = NO;
        [UIView animateWithDuration:0.25 animations:^{
            gPanelWindow.alpha = 1;
            gDockView.alpha = 0;
        }];
    } else {
        [UIView animateWithDuration:0.2 animations:^{
            gPanelWindow.alpha = 0;
            gDockView.alpha = 1;
        } completion:^(BOOL f) {
            if (!gPanelShown) gPanelWindow.hidden = YES;
        }];
    }
}

// Несколько хуков сообщают о режиме редактирования; берём последнее состояние
static void vgRequestEditing(BOOL e) {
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
    loadPrefs();
}

%ctor {
    loadPrefs();
    CFNotificationCenterAddObserver(CFNotificationCenterGetDarwinNotifyCenter(),
        NULL, prefsChanged, CFSTR(PREFS_NOTE), NULL,
        CFNotificationSuspensionBehaviorCoalesce);
}
