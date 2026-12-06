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

#define PREFS_ID   @"com.yourname.voidglass"
#define PREFS_NOTE "com.yourname.voidglass/prefschanged"

static const NSInteger kDockTag  = 0x564F4944;
static const NSInteger kGrayTag  = 0x56475401;
static const NSInteger kTintTag  = 0x56475402;

static BOOL    gTint       = YES;
static BOOL    gHideLabels = YES;
static BOOL    gGlassDock  = YES;
static BOOL    gEditPanel  = YES;
static CGFloat gHue        = 0.6;
static CGFloat gBright     = 0.65;

static __weak UIView *gDockView = nil;

static void loadPrefs(void) {
    NSUserDefaults *d = [[NSUserDefaults alloc] initWithSuiteName:PREFS_ID];
    [d registerDefaults:@{
        @"tintEnabled": @YES,
        @"hideLabels":  @YES,
        @"glassDock":   @YES,
        @"editPanel":   @YES,
        @"hue":         @0.6,
        @"brightness":  @0.65
    }];
    gTint       = [d boolForKey:@"tintEnabled"];
    gHideLabels = [d boolForKey:@"hideLabels"];
    gGlassDock  = [d boolForKey:@"glassDock"];
    gEditPanel  = [d boolForKey:@"editPanel"];
    gHue        = [d floatForKey:@"hue"];
    gBright     = [d floatForKey:@"brightness"];
}

static id vgValue(id obj, NSString *key) {
    @try { return [obj valueForKey:key]; }
    @catch (__unused NSException *e) { return nil; }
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

    Class folderCls = NSClassFromString(@"SBFolderIconView");
    if (folderCls && [self isKindOfClass:folderCls]) {
        iv.layer.cornerCurve = kCACornerCurveContinuous;
        iv.layer.cornerRadius = iv.bounds.size.width * 0.2237;
        iv.layer.borderWidth = 0.6;
        iv.layer.borderColor = [UIColor colorWithWhite:1.0 alpha:0.35].CGColor;
        return;
    }

    UIColor *tint = [UIColor colorWithHue:gHue saturation:0.7 brightness:gBright alpha:1.0];
    vgOverlay(iv, kGrayTag, gTint, [UIColor colorWithWhite:0.5 alpha:1.0], @"colorBlendMode");
    vgOverlay(iv, kTintTag, gTint, tint, @"multiplyBlendMode");
}

%end

// ---------- Док ----------

%hook SBDockView

- (void)layoutSubviews {
    %orig;
    gDockView = self;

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
        circle.layer.borderWidth = 0.6;
        circle.layer.borderColor = [UIColor colorWithWhite:1.0 alpha:0.35].CGColor;
        [circle.widthAnchor constraintEqualToConstant:64].active = YES;
        [circle.heightAnchor constraintEqualToConstant:64].active = YES;

        UIButton *b = [UIButton buttonWithType:UIButtonTypeCustom];
        [b setImage:[UIImage systemImageNamed:items[i][0] withConfiguration:cfg]
           forState:UIControlStateNormal];
        b.tintColor = [UIColor whiteColor];
        b.tag = (NSInteger)i;
        [b addTarget:self action:@selector(tapped:) forControlEvents:UIControlEventTouchUpInside];
        b.translatesAutoresizingMaskIntoConstraints = NO;
        [circle.contentView addSubview:b];
        [NSLayoutConstraint activateConstraints:@[
            [b.leadingAnchor constraintEqualToAnchor:circle.contentView.leadingAnchor],
            [b.trailingAnchor constraintEqualToAnchor:circle.contentView.trailingAnchor],
            [b.topAnchor constraintEqualToAnchor:circle.contentView.topAnchor],
            [b.bottomAnchor constraintEqualToAnchor:circle.contentView.bottomAnchor],
        ]];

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

%hook SBHIconManager
- (void)setEditing:(BOOL)editing {
    %orig;
    dispatch_async(dispatch_get_main_queue(), ^{ vgSetEditing(editing); });
}
%end

%hook SBIconController
- (void)setIsEditing:(BOOL)editing {
    %orig;
    dispatch_async(dispatch_get_main_queue(), ^{ vgSetEditing(editing); });
}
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
