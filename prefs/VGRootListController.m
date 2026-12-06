#import <Preferences/PSListController.h>
#import <UIKit/UIKit.h>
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

@interface VGGradientView : UIView
@end
@implementation VGGradientView
+ (Class)layerClass { return [CAGradientLayer class]; }
@end

@interface VGRootListController : PSViewController
@property (nonatomic, strong) NSUserDefaults *defs;
@property (nonatomic, strong) VGGradientView *brightGradient;
@end

@implementation VGRootListController

#pragma mark - Построение интерфейса

- (void)viewDidLoad {
    [super viewDidLoad];
    self.overrideUserInterfaceStyle = UIUserInterfaceStyleDark;
    self.view.backgroundColor = VGHex(0x121214);

    self.defs = [[NSUserDefaults alloc] initWithSuiteName:PREFS_ID];
    [self.defs registerDefaults:@{
        @"tintEnabled": @YES, @"hideLabels": @YES, @"glassDock": @YES, @"editPanel": @YES,
        @"hue": @0.6, @"brightness": @0.65
    }];

    UIScrollView *scroll = [[UIScrollView alloc] initWithFrame:self.view.bounds];
    scroll.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    scroll.alwaysBounceVertical = YES;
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

    // Заголовок
    UILabel *title = [[UILabel alloc] init];
    title.text = @"Настройки";
    title.textColor = [UIColor whiteColor];
    title.font = [UIFont systemFontOfSize:36 weight:UIFontWeightBold];
    [stack addArrangedSubview:title];

    // Карточка-шапка
    UIView *head = [self rowWithSymbol:@"drop.fill" color:VGHex(0x4A7DFF) size:56
                                 title:@"VoidGlass"
                                   sub:@"Стиль Void Launcher для iOS 15"
                             accessory:nil];
    [stack addArrangedSubview:[self cardWithRows:@[head]]];

    // Иконки
    [stack addArrangedSubview:[self sectionLabel:@"Персонализация"]];
    UISwitch *tintSw = [self switchForKey:@"tintEnabled"];
    UIView *r1 = [self rowWithSymbol:@"paintpalette.fill" color:VGHex(0x7B61FF) size:40
                               title:@"Тонированные иконки" sub:nil accessory:tintSw];
    UIView *r2 = [self sliderRowSymbol:@"eyedropper" color:VGHex(0x4A7DFF)
                                 title:@"Оттенок" key:@"hue" min:0 max:1];
    UIView *r3 = [self sliderRowSymbol:@"sun.max.fill" color:VGHex(0x4A7DFF)
                                 title:@"Яркость" key:@"brightness" min:0.2 max:1];
    [stack addArrangedSubview:[self cardWithRows:@[r1, r2, r3]]];
    [self updateBrightGradient];

    // Главный экран
    [stack addArrangedSubview:[self sectionLabel:@"Главный экран"]];
    UIView *r4 = [self rowWithSymbol:@"eye.slash.fill" color:VGHex(0x2DA57A) size:40
                               title:@"Скрыть подписи иконок" sub:nil
                           accessory:[self switchForKey:@"hideLabels"]];
    UIView *r5 = [self rowWithSymbol:@"square.grid.2x2.fill" color:VGHex(0x4A7DFF) size:40
                               title:@"Стеклянный док" sub:nil
                           accessory:[self switchForKey:@"glassDock"]];
    UIView *r6 = [self rowWithSymbol:@"slider.horizontal.3" color:VGHex(0x7B61FF) size:40
                               title:@"Панель в режиме редактирования" sub:nil
                           accessory:[self switchForKey:@"editPanel"]];
    [stack addArrangedSubview:[self cardWithRows:@[r4, r5, r6]]];

    // Кнопка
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

- (UILabel *)sectionLabel:(NSString *)text {
    UILabel *l = [[UILabel alloc] init];
    l.text = text;
    l.textColor = VGHex(0xBDBDC7);
    l.font = [UIFont systemFontOfSize:14 weight:UIFontWeightSemibold];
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
    t.font = [UIFont systemFontOfSize:(size > 44 ? 22 : 17) weight:(size > 44 ? UIFontWeightBold : UIFontWeightRegular)];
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

- (UISwitch *)switchForKey:(NSString *)key {
    UISwitch *sw = [[UISwitch alloc] init];
    sw.onTintColor = VGHex(0x0A84FF);
    sw.on = [self.defs boolForKey:key];
    sw.accessibilityIdentifier = key;
    [sw addTarget:self action:@selector(switchChanged:) forControlEvents:UIControlEventValueChanged];
    return sw;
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
    } else {
        self.brightGradient = grad;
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

- (void)updateBrightGradient {
    if (!self.brightGradient) return;
    CGFloat h = [self.defs floatForKey:@"hue"];
    CAGradientLayer *gl = (CAGradientLayer *)self.brightGradient.layer;
    gl.colors = @[
        (id)[UIColor colorWithHue:h saturation:0.7 brightness:0.2 alpha:1].CGColor,
        (id)[UIColor colorWithHue:h saturation:0.7 brightness:1.0 alpha:1].CGColor,
    ];
}

#pragma mark - Действия

- (void)notifyTweak {
    CFNotificationCenterPostNotification(CFNotificationCenterGetDarwinNotifyCenter(),
                                         PREFS_NOTE, NULL, NULL, YES);
}

- (void)switchChanged:(UISwitch *)sw {
    [self.defs setBool:sw.isOn forKey:sw.accessibilityIdentifier];
    [self notifyTweak];
}

- (void)sliderChanged:(UISlider *)sl {
    [self.defs setFloat:sl.value forKey:sl.accessibilityIdentifier];
    if ([sl.accessibilityIdentifier isEqualToString:@"hue"]) [self updateBrightGradient];
    [self notifyTweak];
}

- (void)respring {
    pid_t pid;
    const char *args[] = { "sbreload", NULL };
    posix_spawn(&pid, ROOT_PATH("/usr/bin/sbreload"), NULL, NULL,
                (char *const *)args, NULL);
}

@end
