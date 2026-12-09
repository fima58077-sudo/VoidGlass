```objc
#import <Preferences/PSListController.h>
#import <UIKit/UIKit.h>
#import <PhotosUI/PhotosUI.h>
#import <spawn.h>
#import <rootless.h>

#define PREFS_ID   @"com.yourname.voidglass"
#define PREFS_NOTE CFSTR("com.yourname.voidglass/prefschanged")

static UIColor *VGHex(uint32_t h) {
    return [UIColor colorWithRed:((h >> 16) & 0xFF) / 255.0
                           green:((h >> 8) & 0xFF) / 255.0
                            blue:(h & 0xFF) / 255.0
                           alpha:1.0];
}

static void VGPin(UIView *v, UIView *to) {
    v.translatesAutoresizingMaskIntoConstraints = NO;
    [to addSubview:v];
    [NSLayoutConstraint activateConstraints:@[
        [v.leadingAnchor constraintEqualToAnchor:to.leadingAnchor],
        [v.trailingAnchor constraintEqualToAnchor:to.trailingAnchor],
        [v.topAnchor constraintEqualToAnchor:to.topAnchor],
        [v.bottomAnchor constraintEqualToAnchor:to.bottomAnchor],
    ]];
}

static UIImage *VGThumb(void) {
    UIGraphicsImageRenderer *r =
        [[UIGraphicsImageRenderer alloc] initWithSize:CGSizeMake(32, 32)];
    return [r imageWithActions:^(UIGraphicsImageRendererContext *ctx) {
        CGContextSetShadowWithColor(ctx.CGContext, CGSizeMake(0, 1), 2,
                                    [UIColor colorWithWhite:0 alpha:0.4].CGColor);
        [[UIColor whiteColor] setFill];
        [[UIBezierPath bezierPathWithOvalInRect:CGRectMake(3, 3, 26, 26)] fill];
    }];
}

static NSDictionary *VGDefaults(void) {
    return @{
        @"iconStyle": @3, @"iconSize": @1, @"blurLevel": @0,
        @"hideLabels": @YES, @"glassDock": @YES, @"editPanel": @YES,
        @"glintEnabled": @YES, @"folderGlass": @YES,
        @"ccGlass": @YES, @"volumeGlass": @YES,
        @"lockGlass": @YES, @"lockClock": @YES, @"lockFont": @NO, @"lockWeight": @0.3,
        @"hue": @0.6, @"brightness": @0.65, @"glintStrength": @0.7,
        @"bgMode": @0, @"bgPreset": @0, @"bgHue": @0.6,
        @"searchPill": @YES, @"swipeBlur": @YES, @"swipeBlurStrength": @0.7,
        @"glintAnim": @1, @"glassSat": @1.6, @"glassTint": @NO, @"glassShadow": @YES,
        @"launchAnim": @1, @"pageFx": @0, @"pressAnim": @YES, @"ripple": @YES,
        @"bgAnimated": @NO, @"iconCorner": @0.2237, @"iconAlpha": @1.0, @"hideDock": @NO
    };
}

@interface VGGradientView : UIView
@end
@implementation VGGradientView
+ (Class)layerClass { return [CAGradientLayer class]; }
@end

#pragma mark - Базовая страница

@interface VGPageController : PSViewController
@property (nonatomic, strong) NSUserDefaults *defs;
@property (nonatomic, strong) VGGradientView *brightGradient;
- (NSString *)pageTitle;
- (void)buildContent:(UIStackView *)stack;
@end

@implementation VGPageController

- (NSString *)pageTitle { return @"Настройки"; }
- (void)buildContent:(UIStackView *)stack {}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.overrideUserInterfaceStyle = UIUserInterfaceStyleDark;
    self.view.backgroundColor = VGHex(0x121214);

    self.defs = [[NSUserDefaults alloc] initWithSuiteName:PREFS_ID];
    [self.defs registerDefaults:VGDefaults()];

    UIScrollView *scroll = [[UIScrollView alloc] initWithFrame:self.view.bounds];
    scroll.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    scroll.alwaysBounceVertical = YES;
    scroll.keyboardDismissMode = UIScrollViewKeyboardDismissModeOnDrag;
    [self.view addSubview:scroll];

    UIStackView *stack = [[UIStackView alloc] init];
    stack.axis = UILayoutConstraintAxisVertical;
    stack.spacing = 14;
    stack.translatesAutoresizingMaskIntoConstraints = NO;
    [scroll addSubview:stack];
    [NSLayoutConstraint activateConstraints:@[
        [stack.topAnchor constraintEqualToAnchor:scroll.contentLayoutGuide.topAnchor constant:8],
        [stack.bottomAnchor constraintEqualToAnchor:scroll.contentLayoutGuide.bottomAnchor constant:-40],
        [stack.leadingAnchor constraintEqualToAnchor:scroll.frameLayoutGuide.leadingAnchor constant:16],
        [stack.trailingAnchor constraintEqualToAnchor:scroll.frameLayoutGuide.trailingAnchor constant:-16],
    ]];

    UILabel *title = [[UILabel alloc] init];
    title.text = [self pageTitle];
    title.textColor = [UIColor whiteColor];
    title.font = [UIFont systemFontOfSize:36 weight:UIFontWeightBold];
    [stack addArrangedSubview:title];

    [self buildContent:stack];

    UIButton *btn = [UIButton buttonWithType:UIButtonTypeSystem];
    [btn setTitle:@"Применить (респринг)" forState:UIControlStateNormal];
    [btn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    btn.titleLabel.font = [UIFont systemFontOfSize:17 weight:UIFontWeightSemibold];
    btn.backgroundColor = VGHex(0x0A84FF);
    btn.layer.cornerRadius = 26;
    btn.layer.cornerCurve = kCACornerCurveContinuous;
    [btn addTarget:self action:@selector(respring) forControlEvents:UIControlEventTouchUpInside];
    [btn.heightAnchor constraintEqualToConstant:52].active = YES;
    [stack addArrangedSubview:btn];
}

#pragma mark Строительные блоки

- (UILabel *)sectionLabel:(NSString *)text {
    UILabel *l = [[UILabel alloc] init];
    l.text = text;
    l.textColor = VGHex(0xBDBDC7);
    l.font = [UIFont systemFontOfSize:14 weight:UIFontWeightSemibold];
    return l;
}

- (UILabel *)hintLabel:(NSString *)text {
    UILabel *l = [[UILabel alloc] init];
    l.text = text;
    l.textColor = VGHex(0x9A9AA5);
    l.font = [UIFont systemFontOfSize:13];
    l.numberOfLines = 0;
    return l;
}

- (UIView *)cardWithRows:(NSArray<UIView *> *)rows {
    UIView *card = [[UIView alloc] init];
    card.backgroundColor = VGHex(0x202125);
    card.layer.cornerRadius = 28;
    card.layer.cornerCurve = kCACornerCurveContinuous;

    UIStackView *s = [[UIStackView alloc] initWithArrangedSubviews:rows];
    s.axis = UILayoutConstraintAxisVertical;
    s.spacing = 18;
    s.translatesAutoresizingMaskIntoConstraints = NO;
    [card addSubview:s];
    [NSLayoutConstraint activateConstraints:@[
        [s.topAnchor constraintEqualToAnchor:card.topAnchor constant:18],
        [s.bottomAnchor constraintEqualToAnchor:card.bottomAnchor constant:-18],
        [s.leadingAnchor constraintEqualToAnchor:card.leadingAnchor constant:18],
        [s.trailingAnchor constraintEqualToAnchor:card.trailingAnchor constant:-18],
    ]];
    return card;
}

- (UIView *)iconWithSymbol:(NSString *)sym color:(UIColor *)color size:(CGFloat)size {
    UIView *box = [[UIView alloc] init];
    box.backgroundColor = color;
    box.layer.cornerRadius = size * 0.3;
    box.layer.cornerCurve = kCACornerCurveContinuous;
    [box.widthAnchor constraintEqualToConstant:size].active = YES;
    [box.heightAnchor constraintEqualToConstant:size].active = YES;

    UIImageSymbolConfiguration *cfg =
        [UIImageSymbolConfiguration configurationWithPointSize:size * 0.5
                                                        weight:UIImageSymbolWeightMedium];
    UIImageView *iv = [[UIImageView alloc] initWithImage:
        [UIImage systemImageNamed:sym withConfiguration:cfg]];
    iv.tintColor = [UIColor whiteColor];
    iv.contentMode = UIViewContentModeCenter;
    VGPin(iv, box);
    return box;
}

- (UIView *)rowWithSymbol:(NSString *)sym color:(UIColor *)color size:(CGFloat)size
                    title:(NSString *)title sub:(NSString *)sub accessory:(UIView *)acc {
    UILabel *t = [[UILabel alloc] init];
    t.text = title;
    t.textColor = [UIColor whiteColor];
    t.font = [UIFont systemFontOfSize:(size > 44 ? 22 : 17)
                               weight:(size > 44 ? UIFontWeightBold : UIFontWeightRegular)];
    t.numberOfLines = 0;

    UIStackView *labels = [[UIStackView alloc] initWithArrangedSubviews:@[t]];
    labels.axis = UILayoutConstraintAxisVertical;
    labels.spacing = 2;
    if (sub) {
        UILabel *s = [[UILabel alloc] init];
        s.text = sub;
        s.textColor = VGHex(0x9A9AA5);
        s.font = [UIFont systemFontOfSize:14];
        s.numberOfLines = 0;
        [labels addArrangedSubview:s];
    }

    UIStackView *h = [[UIStackView alloc] init];
    h.axis = UILayoutConstraintAxisHorizontal;
    h.alignment = UIStackViewAlignmentCenter;
    h.spacing = 14;
    [h addArrangedSubview:[self iconWithSymbol:sym color:color size:size]];
    [h addArrangedSubview:labels];
    if (acc) {
        [acc setContentHuggingPriority:UILayoutPriorityRequired forAxis:UILayoutConstraintAxisHorizontal];
        [h addArrangedSubview:acc];
    }
    return h;
}

- (UIView *)switchRowSymbol:(NSString *)sym color:(UIColor *)color title:(NSString *)title
                        sub:(NSString *)sub key:(NSString *)key {
    UISwitch *sw = [[UISwitch alloc] init];
    sw.onTintColor = VGHex(0x0A84FF);
    sw.on = [self.defs boolForKey:key];
    sw.accessibilityIdentifier = key;
    [sw addTarget:self action:@selector(switchChanged:) forControlEvents:UIControlEventValueChanged];
    return [self rowWithSymbol:sym color:color size:40 title:title sub:sub accessory:sw];
}

- (UIView *)navRowSymbol:(NSString *)sym color:(UIColor *)color title:(NSString *)title
                     sub:(NSString *)sub page:(Class)page {
    UIImageSymbolConfiguration *cfg =
        [UIImageSymbolConfiguration configurationWithPointSize:16 weight:UIImageSymbolWeightSemibold];
    UIImageView *chev = [[UIImageView alloc] initWithImage:
        [UIImage systemImageNamed:@"chevron.right" withConfiguration:cfg]];
    chev.tintColor = [UIColor whiteColor];
    UIView *row = [self rowWithSymbol:sym color:color size:40 title:title sub:sub accessory:chev];
    row.accessibilityIdentifier = NSStringFromClass(page);
    [row addGestureRecognizer:[[UITapGestureRecognizer alloc] initWithTarget:self
                                                                      action:@selector(navTapped:)]];
    return row;
}

- (UIView *)segmentRowSymbol:(NSString *)sym color:(UIColor *)color title:(NSString *)title
                      items:(NSArray<NSString *> *)items key:(NSString *)key {
    UIView *head = [self rowWithSymbol:sym color:color size:40 title:title sub:nil accessory:nil];
    UISegmentedControl *sc = [[UISegmentedControl alloc] initWithItems:items];
    sc.selectedSegmentIndex = [self.defs integerForKey:key];
    sc.accessibilityIdentifier = key;
    sc.backgroundColor = VGHex(0x2E2F36);
    sc.selectedSegmentTintColor = VGHex(0x5A5B66);
    NSDictionary *a = @{ NSForegroundColorAttributeName: [UIColor whiteColor],
                         NSFontAttributeName: [UIFont systemFontOfSize:11 weight:UIFontWeightSemibold] };
    [sc setTitleTextAttributes:a forState:UIControlStateNormal];
    [sc setTitleTextAttributes:a forState:UIControlStateSelected];
    [sc addTarget:self action:@selector(segChanged:) forControlEvents:UIControlEventValueChanged];
    [sc.heightAnchor constraintEqualToConstant:36].active = YES;
    UIStackView *col = [[UIStackView alloc] initWithArrangedSubviews:@[head, sc]];
    col.axis = UILayoutConstraintAxisVertical;
    col.spacing = 12;
    return col;
}

- (UIView *)linkRowSymbol:(NSString *)sym color:(UIColor *)color title:(NSString *)title
                      sub:(NSString *)sub url:(NSString *)url {
    UIImageSymbolConfiguration *cfg =
        [UIImageSymbolConfiguration configurationWithPointSize:16 weight:UIImageSymbolWeightSemibold];
    UIImageView *chev = [[UIImageView alloc] initWithImage:
        [UIImage systemImageNamed:@"arrow.up.right" withConfiguration:cfg]];
    chev.tintColor = [UIColor whiteColor];
    UIView *row = [self rowWithSymbol:sym color:color size:40 title:title sub:sub accessory:chev];
    row.accessibilityIdentifier = [@"url:" stringByAppendingString:url];
    [row addGestureRecognizer:[[UITapGestureRecognizer alloc] initWithTarget:self
                                                                      action:@selector(navTapped:)]];
    return row;
}

- (UIView *)actionRowSymbol:(NSString *)sym color:(UIColor *)color title:(NSString *)title
                        sub:(NSString *)sub action:(SEL)action {
    UIView *row = [self rowWithSymbol:sym color:color size:40 title:title sub:sub accessory:nil];
    [row addGestureRecognizer:[[UITapGestureRecognizer alloc] initWithTarget:self action:action]];
    return row;
}

- (void)toast:(NSString *)msg {
    UIAlertController *a = [UIAlertController alertControllerWithTitle:msg message:nil
                                                        preferredStyle:UIAlertControllerStyleAlert];
    [a addAction:[UIAlertAction actionWithTitle:@"OK" style:UIAlertActionStyleDefault handler:nil]];
    [self presentViewController:a animated:YES completion:nil];
}

- (UIView *)sliderRowSymbol:(NSString *)sym color:(UIColor *)color title:(NSString *)title
                        key:(NSString *)key min:(float)mn max:(float)mx {
    UIView *head = [self rowWithSymbol:sym color:color size:40 title:title sub:nil accessory:nil];

    VGGradientView *grad = [[VGGradientView alloc] init];
    grad.layer.cornerRadius = 16;
    grad.clipsToBounds = YES;
    CAGradientLayer *gl = (CAGradientLayer *)grad.layer;
    gl.startPoint = CGPointMake(0, 0.5);
    gl.endPoint = CGPointMake(1, 0.5);

    if ([key isEqualToString:@"hue"]) {
        NSMutableArray *cols = [NSMutableArray array];
        for (int i = 0; i <= 12; i++) {
            [cols addObject:(id)[UIColor colorWithHue:i / 12.0 saturation:0.85
                                           brightness:1 alpha:1].CGColor];
        }
        gl.colors = cols;
    } else if ([key isEqualToString:@"brightness"]) {
        self.brightGradient = grad;
        [self updateBrightGradient];
    } else {
        gl.colors = @[ (id)VGHex(0x3A3B42).CGColor, (id)VGHex(0xF2F2F7).CGColor ];
    }

    UISlider *sl = [[UISlider alloc] init];
    sl.minimumValue = mn;
    sl.maximumValue = mx;
    sl.value = [self.defs floatForKey:key];
    sl.accessibilityIdentifier = key;
    sl.minimumTrackTintColor = [UIColor clearColor];
    sl.maximumTrackTintColor = [UIColor clearColor];
    [sl setMinimumTrackImage:[UIImage new] forState:UIControlStateNormal];
    [sl setMaximumTrackImage:[UIImage new] forState:UIControlStateNormal];
    [sl setThumbImage:VGThumb() forState:UIControlStateNormal];
    [sl setThumbImage:VGThumb() forState:UIControlStateHighlighted];
    [sl addTarget:self action:@selector(sliderChanged:) forControlEvents:UIControlEventValueChanged];

    UIView *wrap = [[UIView alloc] init];
    [wrap.heightAnchor constraintEqualToConstant:32].active = YES;
    VGPin(grad, wrap);
    VGPin(sl, wrap);

    UIStackView *col = [[UIStackView alloc] initWithArrangedSubviews:@[head, wrap]];
    col.axis = UILayoutConstraintAxisVertical;
    col.spacing = 12;
    return col;
} 