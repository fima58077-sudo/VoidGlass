
````objc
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
````

```objc
- (void)updateBrightGradient {
    if (!self.brightGradient) return;
    CGFloat h = [self.defs floatForKey:@"hue"];
    CAGradientLayer *gl = (CAGradientLayer *)self.brightGradient.layer;
    gl.colors = @[
        (id)[UIColor colorWithHue:h saturation:0.7 brightness:0.2 alpha:1].CGColor,
        (id)[UIColor colorWithHue:h saturation:0.7 brightness:1.0 alpha:1].CGColor,
    ];
}

#pragma mark Действия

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

- (void)segChanged:(UISegmentedControl *)sc {
    [self.defs setInteger:sc.selectedSegmentIndex forKey:sc.accessibilityIdentifier];
    [self notifyTweak];
}

- (void)navTapped:(UITapGestureRecognizer *)g {
    NSString *ident = g.view.accessibilityIdentifier;
    if ([ident hasPrefix:@"url:"]) {
        NSURL *u = [NSURL URLWithString:[ident substringFromIndex:4]];
        if (u) [[UIApplication sharedApplication] openURL:u options:@{} completionHandler:nil];
        return;
    }
    Class c = NSClassFromString(ident);
    if (!c) return;
    UIViewController *vc = [[c alloc] init];
    [self.navigationController pushViewController:vc animated:YES];
}

- (void)respring {
    pid_t pid;
    const char *args[] = { "sbreload", NULL };
    posix_spawn(&pid, ROOT_PATH("/usr/bin/sbreload"), NULL, NULL,
                (char *const *)args, NULL);
}

@end

#pragma mark - Страницы

@interface VGHomePage : VGPageController
@end
@implementation VGHomePage
- (NSString *)pageTitle { return @"Главный экран"; }
- (void)buildContent:(UIStackView *)stack {
    UIView *a = [self switchRowSymbol:@"eye.slash.fill" color:VGHex(0x2DA57A)
                                title:@"Скрыть подписи иконок" sub:nil key:@"hideLabels"];
    UIView *b = [self switchRowSymbol:@"slider.horizontal.3" color:VGHex(0x7B61FF)
                                title:@"Панель в режиме редактирования"
                                  sub:@"Кнопки внизу при зажатии пустого места" key:@"editPanel"];
    UIView *c = [self switchRowSymbol:@"magnifyingglass" color:VGHex(0x4A7DFF)
                                title:@"Поиск вместо точек"
                                  sub:@"Пилюля «Поиск» и кнопка Siri над доком" key:@"searchPill"];
    [stack addArrangedSubview:[self cardWithRows:@[a, b, c]]];

    UIView *cr = [self sliderRowSymbol:@"app.fill" color:VGHex(0xE0A030)
                                 title:@"Скругление иконок" key:@"iconCorner" min:0.0 max:0.5];
    UIView *al = [self sliderRowSymbol:@"circle.dashed" color:VGHex(0x4A7DFF)
                                 title:@"Прозрачность иконок" key:@"iconAlpha" min:0.3 max:1.0];
    [stack addArrangedSubview:[self cardWithRows:@[cr, al]]];
    [stack addArrangedSubview:[self hintLabel:@"Скругление: слева квадрат, справа круг. По умолчанию как в iOS."]];

    UIView *hd = [self switchRowSymbol:@"dock.rectangle" color:VGHex(0x8E96A3)
                                 title:@"Скрыть док" sub:@"Иконки из дока станут недоступны" key:@"hideDock"];
    [stack addArrangedSubview:[self cardWithRows:@[hd]]];
}
@end

@interface VGIconsPage : VGPageController
@end
@implementation VGIconsPage
- (NSString *)pageTitle { return @"Иконки"; }
- (void)buildContent:(UIStackView *)stack {
    UIView *st = [self segmentRowSymbol:@"paintpalette.fill" color:VGHex(0x7B61FF)
                                  title:@"Стиль иконок"
                                  items:@[@"Красочный", @"Тёмный", @"Прозрачный", @"Тонированный"]
                                    key:@"iconStyle"];
    [stack addArrangedSubview:[self cardWithRows:@[st]]];

    UIView *h = [self sliderRowSymbol:@"eyedropper" color:VGHex(0x4A7DFF)
                                title:@"Оттенок" key:@"hue" min:0 max:1];
    UIView *br = [self sliderRowSymbol:@"sun.max.fill" color:VGHex(0x4A7DFF)
                                 title:@"Яркость" key:@"brightness" min:0.2 max:1];
    [stack addArrangedSubview:[self cardWithRows:@[h, br]]];
    [stack addArrangedSubview:[self hintLabel:@"Оттенок и яркость работают в стиле «Тонированный» и красят часы на экране блокировки. Изменения применяются сразу."]];

    UIView *sz = [self segmentRowSymbol:@"arrow.up.left.and.arrow.down.right" color:VGHex(0x2DA57A)
                                  title:@"Размер иконок"
                                  items:@[@"Маленький", @"Средний", @"Большой", @"Огромный"]
                                    key:@"iconSize"];
    [stack addArrangedSubview:[self cardWithRows:@[sz]]];
}
@end

@interface VGGlintPage : VGPageController
@end
@implementation VGGlintPage
- (NSString *)pageTitle { return @"Блик"; }
- (void)buildContent:(UIStackView *)stack {
    UIView *a = [self switchRowSymbol:@"sparkles" color:VGHex(0xE0A030)
                                title:@"Блик и светящаяся кромка"
                                  sub:@"Эффект «жидкого стекла» на иконках, доке и панелях" key:@"glintEnabled"];
    UIView *b = [self sliderRowSymbol:@"circle.lefthalf.filled" color:VGHex(0xE0A030)
                                title:@"Сила блика" key:@"glintStrength" min:0.1 max:1];
    [stack addArrangedSubview:[self cardWithRows:@[a, b]]];

    UIView *an = [self segmentRowSymbol:@"wand.and.stars" color:VGHex(0x7B61FF)
                                  title:@"Анимация блика"
                                  items:@[@"Выкл", @"Мерцание", @"Пульс", @"Дыхание"] key:@"glintAnim"];
    [stack addArrangedSubview:[self cardWithRows:@[an]]];

    UIView *sat = [self sliderRowSymbol:@"drop.fill" color:VGHex(0x4A7DFF)
                                  title:@"Насыщенность стекла" key:@"glassSat" min:1.0 max:2.4];
    UIView *tint = [self switchRowSymbol:@"paintbrush.fill" color:VGHex(0x7B61FF)
                                   title:@"Цветное стекло"
                                     sub:@"Окрашивает стекло в оттенок иконок" key:@"glassTint"];
    UIView *sh = [self switchRowSymbol:@"shadow" color:VGHex(0x8E96A3)
                                 title:@"Мягкая тень" sub:@"Под доком" key:@"glassShadow"];
    [stack addArrangedSubview:[self cardWithRows:@[sat, tint, sh]]];
    [stack addArrangedSubview:[self hintLabel:@"Идеи анимированного блика, тени и тонировки взяты из LiquidGlassKit (MIT, Muhittin Camdali). Настоящего преломления света на iOS 15 нет."]];
}
@end

@interface VGAppearancePage : VGPageController
@end
@implementation VGAppearancePage
- (NSString *)pageTitle { return @"Внешний вид"; }
- (void)buildContent:(UIStackView *)stack {
    UIView *bl = [self segmentRowSymbol:@"drop.fill" color:VGHex(0x4A7DFF)
                                  title:@"Размытие"
                                  items:@[@"Лёгкое", @"Среднее", @"Сильное", @"Макс."]
                                    key:@"blurLevel"];
    [stack addArrangedSubview:[self cardWithRows:@[bl]]];
    UIView *a = [self switchRowSymbol:@"square.grid.2x2.fill" color:VGHex(0x4A7DFF)
                                title:@"Стеклянный док" sub:nil key:@"glassDock"];
    UIView *b = [self switchRowSymbol:@"folder.fill" color:VGHex(0x4A7DFF)
                                title:@"Стеклянные папки" sub:nil key:@"folderGlass"];
    [stack addArrangedSubview:[self cardWithRows:@[a, b]]];

    UIView *sw = [self switchRowSymbol:@"square.stack.3d.down.right.fill" color:VGHex(0x7B61FF)
                                 title:@"Размытие при листании"
                                   sub:@"Страницы размываются, пока ты листаешь" key:@"swipeBlur"];
    UIView *sws = [self sliderRowSymbol:@"circle.lefthalf.filled" color:VGHex(0x7B61FF)
                                  title:@"Сила размытия" key:@"swipeBlurStrength" min:0.2 max:1];
    [stack addArrangedSubview:[self cardWithRows:@[sw, sws]]];
}
@end

@interface VGControlCenterPage : VGPageController
@end
@implementation VGControlCenterPage
- (NSString *)pageTitle { return @"Центр управления"; }
- (void)buildContent:(UIStackView *)stack {
    UIView *a = [self switchRowSymbol:@"switch.2" color:VGHex(0x1E8E94)
                                title:@"Стеклянные плитки"
                                  sub:@"Блик и кромка на модулях Центра управления" key:@"ccGlass"];
    [stack addArrangedSubview:[self cardWithRows:@[a]]];
}
@end

@interface VGVolumePage : VGPageController
@end
@implementation VGVolumePage
- (NSString *)pageTitle { return @"Панель громкости"; }
- (void)buildContent:(UIStackView *)stack {
    UIView *a = [self switchRowSymbol:@"speaker.wave.2.fill" color:VGHex(0xE5533D)
                                title:@"Стеклянная панель громкости" sub:nil key:@"volumeGlass"];
    [stack addArrangedSubview:[self cardWithRows:@[a]]];
}
@end

@interface VGLockPage : VGPageController
@end
@implementation VGLockPage
- (NSString *)pageTitle { return @"Экран блокировки"; }
- (void)buildContent:(UIStackView *)stack {
    UIView *n = [self switchRowSymbol:@"bell.fill" color:VGHex(0x2DA57A)
                                title:@"Стеклянные уведомления" sub:nil key:@"lockGlass"];
    UIView *c = [self switchRowSymbol:@"clock.fill" color:VGHex(0x7B61FF)
                                title:@"Цветные часы"
                                  sub:@"Часы и дата в тон иконкам" key:@"lockClock"];
    [stack addArrangedSubview:[self cardWithRows:@[n, c]]];

    UIView *f = [self switchRowSymbol:@"textformat" color:VGHex(0x4A7DFF)
                                title:@"Свой шрифт часов" sub:nil key:@"lockFont"];
    UIView *w = [self sliderRowSymbol:@"bold" color:VGHex(0x4A7DFF)
                                title:@"Толщина шрифта" key:@"lockWeight" min:-0.6 max:0.62];
    [stack addArrangedSubview:[self cardWithRows:@[f, w]]];
}
@end
```

```objc
static UIImage *VGFit(UIImage *img, CGSize size) {
    CGFloat k = MAX(size.width / img.size.width, size.height / img.size.height);
    CGSize d = CGSizeMake(img.size.width * k, img.size.height * k);
    UIGraphicsImageRenderer *r = [[UIGraphicsImageRenderer alloc] initWithSize:size];
    return [r imageWithActions:^(UIGraphicsImageRendererContext *ctx) {
        [img drawInRect:CGRectMake((size.width - d.width) / 2, (size.height - d.height) / 2, d.width, d.height)];
    }];
}

@interface VGBackgroundPage : VGPageController <PHPickerViewControllerDelegate>
@end
@implementation VGBackgroundPage
- (NSString *)pageTitle { return @"Фон"; }
- (void)buildContent:(UIStackView *)stack {
    UIView *mode = [self segmentRowSymbol:@"photo.fill" color:VGHex(0x7B61FF)
                                    title:@"Фон главного экрана"
                                    items:@[@"Системный", @"Градиент", @"Цвет", @"Фото"] key:@"bgMode"];
    [stack addArrangedSubview:[self cardWithRows:@[mode]]];

    UIView *pr = [self segmentRowSymbol:@"paintbrush.fill" color:VGHex(0x4A7DFF)
                                  title:@"Градиент"
                                  items:@[@"Ночь", @"Неон", @"Лес", @"Закат", @"Океан"] key:@"bgPreset"];
    UIView *hue = [self sliderRowSymbol:@"eyedropper" color:VGHex(0x4A7DFF)
                                  title:@"Цвет фона" key:@"bgHue" min:0 max:1];
    [stack addArrangedSubview:[self cardWithRows:@[pr, hue]]];

    UIView *pick = [self actionRowSymbol:@"photo.on.rectangle" color:VGHex(0x2DA57A)
                                   title:@"Выбрать фото" sub:@"Своя картинка вместо обоев" action:@selector(pickPhoto)];
    UIView *clear = [self actionRowSymbol:@"trash.fill" color:VGHex(0xE5533D)
                                    title:@"Убрать фото" sub:nil action:@selector(clearPhoto)];
    [stack addArrangedSubview:[self cardWithRows:@[pick, clear]]];
    [stack addArrangedSubview:[self hintLabel:@"Фон рисуется под иконками главного экрана. Обои экрана блокировки остаются системными: их меняют в Настройках → Обои."]];
}

- (void)pickPhoto {
    PHPickerConfiguration *cfg = [[PHPickerConfiguration alloc] init];
    cfg.filter = [PHPickerFilter imagesFilter];
    cfg.selectionLimit = 1;
    PHPickerViewController *p = [[PHPickerViewController alloc] initWithConfiguration:cfg];
    p.delegate = self;
    [self presentViewController:p animated:YES completion:nil];
}

- (void)picker:(PHPickerViewController *)picker didFinishPicking:(NSArray<PHPickerResult *> *)results {
    [picker dismissViewControllerAnimated:YES completion:nil];
    NSItemProvider *ip = results.firstObject.itemProvider;
    if (!ip || ![ip canLoadObjectOfClass:[UIImage class]]) return;
    [ip loadObjectOfClass:[UIImage class] completionHandler:^(id img, NSError *err) {
        if (![img isKindOfClass:[UIImage class]]) return;
        NSData *d = UIImageJPEGRepresentation(VGFit(img, CGSizeMake(750, 1334)), 0.6);
        dispatch_async(dispatch_get_main_queue(), ^{
            [self.defs setObject:d forKey:@"bgPhoto"];
            [self.defs setInteger:3 forKey:@"bgMode"];
            [self notifyTweak];
            [self toast:@"Фото установлено"];
        });
    }];
}

- (void)clearPhoto {
    [self.defs removeObjectForKey:@"bgPhoto"];
    [self.defs setInteger:0 forKey:@"bgMode"];
    [self notifyTweak];
    [self toast:@"Фото убрано"];
}
@end

@interface VGBackupPage : VGPageController
@end
@implementation VGBackupPage
- (NSString *)pageTitle { return @"Резервная копия"; }
- (void)buildContent:(UIStackView *)stack {
    UIView *a = [self actionRowSymbol:@"doc.on.doc.fill" color:VGHex(0x4A7DFF)
                                title:@"Скопировать настройки"
                                  sub:@"В буфер обмена" action:@selector(copySettings)];
    UIView *b = [self actionRowSymbol:@"doc.on.clipboard.fill" color:VGHex(0x2DA57A)
                                title:@"Вставить настройки"
                                  sub:@"Из буфера обмена" action:@selector(pasteSettings)];
    UIView *c = [self actionRowSymbol:@"arrow.counterclockwise" color:VGHex(0xE5533D)
                                title:@"Сбросить всё"
                                  sub:@"Вернуть значения по умолчанию" action:@selector(resetSettings)];
    [stack addArrangedSubview:[self cardWithRows:@[a, b, c]]];
}

- (void)copySettings {
    NSMutableDictionary *d = [NSMutableDictionary dictionary];
    for (NSString *k in VGDefaults()) d[k] = [self.defs objectForKey:k] ?: VGDefaults()[k];
    NSData *j = [NSJSONSerialization dataWithJSONObject:d options:NSJSONWritingSortedKeys error:nil];
    [UIPasteboard generalPasteboard].string = [[NSString alloc] initWithData:j encoding:NSUTF8StringEncoding];
    [self toast:@"Настройки скопированы"];
}

- (void)pasteSettings {
    NSData *j = [[UIPasteboard generalPasteboard].string dataUsingEncoding:NSUTF8StringEncoding];
    id obj = j ? [NSJSONSerialization JSONObjectWithData:j options:0 error:nil] : nil;
    if (![obj isKindOfClass:[NSDictionary class]]) { [self toast:@"В буфере нет настроек"]; return; }
    for (NSString *k in VGDefaults()) if (obj[k]) [self.defs setObject:obj[k] forKey:k];
    [self notifyTweak];
    [self toast:@"Готово. Сделай респринг"];
}

- (void)resetSettings {
    for (NSString *k in VGDefaults()) [self.defs removeObjectForKey:k];
    [self notifyTweak];
    [self toast:@"Сброшено. Сделай респринг"];
}
@end

@interface VGAboutPage : VGPageController
@end
@implementation VGAboutPage
- (NSString *)pageTitle { return @"О твике"; }
- (void)buildContent:(UIStackView *)stack {
    UIView *h = [self rowWithSymbol:@"drop.fill" color:VGHex(0x4A7DFF) size:56
                              title:@"VoidGlass" sub:@"Версия 0.9.5" accessory:nil];
    [stack addArrangedSubview:[self cardWithRows:@[h]]];
    UIView *w = [self actionRowSymbol:@"hand.wave.fill" color:VGHex(0xE5533D)
                                title:@"Показать приветствие"
                                  sub:@"Приветствие и «Что нового»" action:@selector(showWelcome)];
    [stack addArrangedSubview:[self cardWithRows:@[w]]];
    [stack addArrangedSubview:[self hintLabel:@"Rootless-твик для iOS 15 (Dopamine). Стиль вдохновлён Void Launcher от AnonLab."]];
}
- (void)showWelcome {
    CFNotificationCenterPostNotification(CFNotificationCenterGetDarwinNotifyCenter(),
        CFSTR("com.yourname.voidglass/welcome"), NULL, NULL, YES);
    [self toast:@"Открой главный экран"];
}
@end

@interface VGAnimationsPage : VGPageController
@end
@implementation VGAnimationsPage
- (NSString *)pageTitle { return @"Анимации"; }
- (void)buildContent:(UIStackView *)stack {
    UIView *la = [self segmentRowSymbol:@"wand.and.stars" color:VGHex(0x7B61FF)
                                  title:@"Открытие приложения"
                                  items:@[@"Выкл", @"Размытие", @"Волны", @"Свечение"] key:@"launchAnim"];
    [stack addArrangedSubview:[self cardWithRows:@[la]]];
    [stack addArrangedSubview:[self hintLabel:@"Эффект запускается вместе с системной анимацией и заменить её не может."]];

    UIView *pf = [self segmentRowSymbol:@"square.stack.3d.down.right.fill" color:VGHex(0x4A7DFF)
                                  title:@"Листание страниц"
                                  items:@[@"Выкл", @"Масштаб", @"Карусель", @"Веер"] key:@"pageFx"];
    [stack addArrangedSubview:[self cardWithRows:@[pf]]];

    UIView *pr = [self switchRowSymbol:@"hand.tap.fill" color:VGHex(0xE0A030)
                                 title:@"Пружинка при нажатии" sub:@"Иконка «вдавливается» и возвращается" key:@"pressAnim"];
    UIView *rp = [self switchRowSymbol:@"circle.circle" color:VGHex(0x2DA57A)
                                 title:@"Рябь при касании" sub:@"Круги расходятся от пальца по фону" key:@"ripple"];
    UIView *bg = [self switchRowSymbol:@"sparkles" color:VGHex(0xE5533D)
                                 title:@"Живой фон" sub:@"Градиент медленно «плывёт» (раздел «Фон»)" key:@"bgAnimated"];
    [stack addArrangedSubview:[self cardWithRows:@[pr, rp, bg]]];
}
@end

@interface VGProfilesPage : VGPageController
@end
@implementation VGProfilesPage
- (NSString *)pageTitle { return @"Профили"; }
- (void)buildContent:(UIStackView *)stack {
    [stack addArrangedSubview:[self hintLabel:@"Сохрани набор настроек в слот и возвращайся к нему одним нажатием."]];
    for (int n = 1; n <= 3; n++) {
        UIView *s = [self actionRowSymbol:@"square.and.arrow.down.fill" color:VGHex(0x4A7DFF)
                                    title:[NSString stringWithFormat:@"Сохранить в профиль %d", n]
                                      sub:nil action:@selector(profileTap:)];
        s.accessibilityIdentifier = [NSString stringWithFormat:@"save:%d", n];
        UIView *l = [self actionRowSymbol:@"arrow.down.doc.fill" color:VGHex(0x2DA57A)
                                    title:[NSString stringWithFormat:@"Загрузить профиль %d", n]
                                      sub:nil action:@selector(profileTap:)];
        l.accessibilityIdentifier = [NSString stringWithFormat:@"load:%d", n];
        [stack addArrangedSubview:[self cardWithRows:@[s, l]]];
    }
}
- (void)profileTap:(UITapGestureRecognizer *)g {
    NSArray *parts = [g.view.accessibilityIdentifier componentsSeparatedByString:@":"];
    if (parts.count != 2) return;
    NSString *key = [NSString stringWithFormat:@"profile.%@", parts[1]];
    if ([parts[0] isEqualToString:@"save"]) {
        NSMutableDictionary *d = [NSMutableDictionary dictionary];
        for (NSString *k in VGDefaults()) d[k] = [self.defs objectForKey:k] ?: VGDefaults()[k];
        [self.defs setObject:d forKey:key];
        [self toast:[NSString stringWithFormat:@"Сохранено в профиль %@", parts[1]]];
    } else {
        NSDictionary *d = [self.defs dictionaryForKey:key];
        if (!d) { [self toast:@"Этот профиль пуст"]; return; }
        for (NSString *k in VGDefaults()) if (d[k]) [self.defs setObject:d[k] forKey:k];
        [self notifyTweak];
        [self toast:[NSString stringWithFormat:@"Профиль %@ загружен", parts[1]]];
    }
}
@end

@interface VGSoonPage : VGPageController
@end
@implementation VGSoonPage
- (NSString *)pageTitle { return @"Скоро"; }

- (UIView *)soonBadge {
    UIButton *b = [UIButton buttonWithType:UIButtonTypeCustom];
    [b setTitle:@"СКОРО" forState:UIControlStateNormal];
    [b setTitleColor:VGHex(0x6EA8FF) forState:UIControlStateNormal];
    b.titleLabel.font = [UIFont systemFontOfSize:11 weight:UIFontWeightBold];
    b.backgroundColor = [VGHex(0x0A84FF) colorWithAlphaComponent:0.2];
    b.layer.cornerRadius = 10;

#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wdeprecated-declarations"
    b.contentEdgeInsets = UIEdgeInsetsMake(5, 10, 5, 10);
#pragma clang diagnostic pop

    b.userInteractionEnabled = NO;
    return b;
}

- (void)buildContent:(UIStackView *)stack {
    [stack addArrangedSubview:[self hintLabel:@"Что мы готовим к версии 1.0. Сроки могут меняться."]];
    NSArray *items = @[
        @[@"lock.fill", @0x2DA57A, @"Экран блокировки", @"Полная кастомизация: часы, виджеты, кнопки, пароль"],
        @[@"drop.fill", @0x4A7DFF, @"Преломление стекла", @"Шейдер на Metal для дока и кнопок"],
        @[@"hand.tap.fill", @0xE0A030, @"Жесты", @"Двойное касание: поиск, блокировка, Siri"],
        @[@"square.grid.2x2.fill", @0x7B61FF, @"Виджеты на экране", @"Свои карточки прямо между иконками"],
        @[@"play.circle.fill", @0xE5533D, @"Анимация разблокировки", @"Растворение, волна, стекло"],
    ];
    NSMutableArray *rows = [NSMutableArray array];
    for (NSArray *it in items) {
        [rows addObject:[self rowWithSymbol:it[0] color:VGHex([it[1] unsignedIntValue]) size:40
                                      title:it[2] sub:it[3] accessory:[self soonBadge]]];
    }
    [stack addArrangedSubview:[self cardWithRows:rows]];
}
@end

#pragma mark - Корневая страница

@interface VGRootListController : VGPageController <UITextFieldDelegate>
@property (nonatomic, strong) UIStackView *normalStack;
@property (nonatomic, strong) UIStackView *resultsStack;
@end

@implementation VGRootListController

- (NSString *)pageTitle { return @"Настройки"; }

// Индекс для поиска: название, раздел, страница, значок, цвет, ключевые слова
- (NSArray *)searchIndex {
    return @[
        @[@"Скрыть подписи иконок", @"Главный экран", [VGHomePage class], @"eye.slash.fill", @0x2DA57A, @"подписи названия текст"],
        @[@"Панель в режиме редактирования", @"Главный экран", [VGHomePage class], @"slider.horizontal.3", @0x7B61FF, @"кнопки зажать редактирование"],
        @[@"Поиск вместо точек", @"Главный экран", [VGHomePage class], @"magnifyingglass", @0x4A7DFF, @"пилюля siri сири кубик кнопка точки страниц"],
        @[@"Скругление иконок", @"Главный экран", [VGHomePage class], @"app.fill", @0xE0A030, @"круг квадрат форма радиус"],
        @[@"Прозрачность иконок", @"Главный экран", [VGHomePage class], @"circle.dashed", @0x4A7DFF, @"прозрачные"],
        @[@"Скрыть док", @"Главный экран", [VGHomePage class], @"dock.rectangle", @0x8E96A3, @"панель внизу"],
        @[@"Стиль иконок", @"Иконки", [VGIconsPage class], @"paintpalette.fill", @0x7B61FF, @"красочный тёмный прозрачный тонированный"],
        @[@"Оттенок", @"Иконки", [VGIconsPage class], @"eyedropper", @0x4A7DFF, @"цвет"],
        @[@"Яркость", @"Иконки", [VGIconsPage class], @"sun.max.fill", @0x4A7DFF, @"светлее темнее"],
        @[@"Размер иконок", @"Иконки", [VGIconsPage class], @"arrow.up.left.and.arrow.down.right", @0x2DA57A, @"маленький средний большой огромный"],
        @[@"Блик и светящаяся кромка", @"Блик", [VGGlintPage class], @"sparkles", @0xE0A030, @"жидкое стекло"],
        @[@"Сила блика", @"Блик", [VGGlintPage class], @"circle.lefthalf.filled", @0xE0A030, @"яркость блеск"],
        @[@"Анимация блика", @"Блик", [VGGlintPage class], @"wand.and.stars", @0x7B61FF, @"мерцание пульс дыхание shimmer"],
        @[@"Насыщенность стекла", @"Блик", [VGGlintPage class], @"drop.fill", @0x4A7DFF, @"яркость цвет"],
        @[@"Цветное стекло", @"Блик", [VGGlintPage class], @"paintbrush.fill", @0x7B61FF, @"оттенок тонировка"],
        @[@"Мягкая тень", @"Блик", [VGGlintPage class], @"shadow", @0x8E96A3, @"тень док"],
        @[@"Размытие", @"Внешний вид", [VGAppearancePage class], @"drop.fill", @0x4A7DFF, @"блюр лёгкое сильное"],
        @[@"Стеклянный док", @"Внешний вид", [VGAppearancePage class], @"square.grid.2x2.fill", @0x4A7DFF, @"док панель"],
        @[@"Стеклянные папки", @"Внешний вид", [VGAppearancePage class], @"folder.fill", @0x4A7DFF, @"папка"],
        @[@"Размытие при листании", @"Внешний вид", [VGAppearancePage class], @"square.stack.3d.down.right.fill", @0x7B61FF, @"страницы свайп листать"],
        @[@"Открытие приложения", @"Анимации", [VGAnimationsPage class], @"wand.and.stars", @0x7B61FF, @"запуск размытие волны свечение"],
        @[@"Листание страниц", @"Анимации", [VGAnimationsPage class], @"square.stack.3d.down.right.fill", @0x4A7DFF, @"масштаб карусель веер эффект"],
        @[@"Пружинка при нажатии", @"Анимации", [VGAnimationsPage class], @"hand.tap.fill", @0xE0A030, @"нажатие касание"],
        @[@"Рябь при касании", @"Анимации", [VGAnimationsPage class], @"circle.circle", @0x2DA57A, @"круги волны фон"],
        @[@"Живой фон", @"Анимации", [VGAnimationsPage class], @"sparkles", @0xE5533D, @"градиент плывёт анимированный"],
        @[@"Стеклянные плитки", @"Центр управления", [VGControlCenterPage class], @"switch.2", @0x1E8E94, @"плитки модули"],
        @[@"Стеклянная панель громкости", @"Панель громкости", [VGVolumePage class], @"speaker.wave.2.fill", @0xE5533D, @"звук hud"],
        @[@"Стеклянные уведомления", @"Экран блокировки", [VGLockPage class], @"bell.fill", @0x2DA57A, @"уведомление"],
        @[@"Цветные часы", @"Экран блокировки", [VGLockPage class], @"clock.fill", @0x7B61FF, @"время дата"],
        @[@"Свой шрифт часов", @"Экран блокировки", [VGLockPage class], @"textformat", @0x4A7DFF, @"шрифт"],
        @[@"Толщина шрифта", @"Экран блокировки", [VGLockPage class], @"bold", @0x4A7DFF, @"жирный тонкий часы"],
        @[@"Фон главного экрана", @"Фон", [VGBackgroundPage class], @"photo.fill", @0x7B61FF, @"обои градиент цвет фото картинка"],
        @[@"Выбрать фото", @"Фон", [VGBackgroundPage class], @"photo.on.rectangle", @0x2DA57A, @"обои картинка галерея"],
        @[@"Профили настроек", @"Профили", [VGProfilesPage class], @"rectangle.stack.fill", @0x4A7DFF, @"сохранить загрузить слот набор"],
        @[@"Скопировать настройки", @"Резервная копия", [VGBackupPage class], @"doc.on.doc.fill", @0x4A7DFF, @"экспорт бэкап"],
        @[@"Сбросить всё", @"Резервная копия", [VGBackupPage class], @"arrow.counterclockwise", @0xE5533D, @"сброс по умолчанию"],
        @[@"Планы на версию 1.0", @"Скоро", [VGSoonPage class], @"hourglass", @0xE5533D, @"roadmap скоро будущее"],
        @[@"Показать приветствие", @"О твике", [VGAboutPage class], @"hand.wave.fill", @0xE5533D, @"что нового обновление версия"],
    ];
}

- (void)buildContent:(UIStackView *)stack {
    UITextField *tf = [[UITextField alloc] init];
    tf.backgroundColor = VGHex(0x202125);
    tf.layer.cornerRadius = 24;
    tf.layer.cornerCurve = kCACornerCurveContinuous;
    tf.clipsToBounds = YES;
    tf.textColor = [UIColor whiteColor];
    tf.tintColor = VGHex(0x0A84FF);
    tf.attributedPlaceholder = [[NSAttributedString alloc] initWithString:@"Поиск по настройкам"
        attributes:@{ NSForegroundColorAttributeName: VGHex(0x9A9AA5) }];
    UIImageSymbolConfiguration *cfg =
        [UIImageSymbolConfiguration configurationWithPointSize:17 weight:UIImageSymbolWeightMedium];
    UIImageView *mag = [[UIImageView alloc] initWithImage:
        [UIImage systemImageNamed:@"magnifyingglass" withConfiguration:cfg]];
    mag.tintColor = VGHex(0x9A9AA5);
    mag.contentMode = UIViewContentModeCenter;
    mag.frame = CGRectMake(0, 0, 46, 24);
    tf.leftView = mag;
    tf.leftViewMode = UITextFieldViewModeAlways;
    tf.clearButtonMode = UITextFieldViewModeWhileEditing;
    tf.returnKeyType = UIReturnKeySearch;
    tf.autocorrectionType = UITextAutocorrectionTypeNo;
    tf.keyboardAppearance = UIKeyboardAppearanceDark;
    tf.delegate = self;
    [tf addTarget:self action:@selector(searchChanged:) forControlEvents:UIControlEventEditingChanged];
    [tf.heightAnchor constraintEqualToConstant:48].active = YES;
    [stack addArrangedSubview:tf];

    UIStackView *normal = [[UIStackView alloc] init];
    normal.axis = UILayoutConstraintAxisVertical;
    normal.spacing = 14;
    UIStackView *results = [[UIStackView alloc] init];
    results.axis = UILayoutConstraintAxisVertical;
    results.spacing = 14;
    results.hidden = YES;
    self.normalStack = normal;
    self.resultsStack = results;
    [stack addArrangedSubview:normal];
    [stack addArrangedSubview:results];

    UIView *head = [self rowWithSymbol:@"drop.fill" color:VGHex(0x4A7DFF) size:56
                                 title:@"VoidGlass"
                                   sub:@"Стиль Void Launcher для iOS 15"
                             accessory:nil];
    [normal addArrangedSubview:[self cardWithRows:@[head]]];

    [normal addArrangedSubview:[self sectionLabel:@"Персонализация"]];
    NSArray *rows = @[
        [self navRowSymbol:@"photo.fill" color:VGHex(0x7B61FF) title:@"Фон"
                       sub:@"Градиент, цвет, своё фото" page:[VGBackgroundPage class]],
        [self navRowSymbol:@"house.fill" color:VGHex(0x4A7DFF) title:@"Главный экран"
                       sub:@"Иконки, док, поиск, редактирование" page:[VGHomePage class]],
        [self navRowSymbol:@"paintpalette.fill" color:VGHex(0x7B61FF) title:@"Иконки"
                       sub:@"Стиль, цвет, размер" page:[VGIconsPage class]],
        [self navRowSymbol:@"sparkles" color:VGHex(0xE0A030) title:@"Блик"
                       sub:@"Жидкое стекло и анимация блика" page:[VGGlintPage class]],
        [self navRowSymbol:@"drop.fill" color:VGHex(0x4A7DFF) title:@"Внешний вид"
                       sub:@"Размытие, док, папки" page:[VGAppearancePage class]],
        [self navRowSymbol:@"wand.and.stars" color:VGHex(0xE5533D) title:@"Анимации"
                       sub:@"Открытие, листание, рябь" page:[VGAnimationsPage class]],
    ];
    [normal addArrangedSubview:[self cardWithRows:rows]];

    [normal addArrangedSubview:[self sectionLabel:@"Элементы управления"]];
    NSArray *rows2 = @[
        [self navRowSymbol:@"switch.2" color:VGHex(0x1E8E94) title:@"Центр управления"
                       sub:nil page:[VGControlCenterPage class]],
        [self navRowSymbol:@"speaker.wave.2.fill" color:VGHex(0xE5533D) title:@"Панель громкости"
                       sub:nil page:[VGVolumePage class]],
        [self navRowSymbol:@"lock.fill" color:VGHex(0x2DA57A) title:@"Экран блокировки"
                       sub:@"Уведомления, часы" page:[VGLockPage class]],
    ];
    [normal addArrangedSubview:[self cardWithRows:rows2]];

    [normal addArrangedSubview:[self sectionLabel:@"Управление"]];
    NSArray *rows3 = @[
        [self navRowSymbol:@"rectangle.stack.fill" color:VGHex(0x4A7DFF) title:@"Профили"
                       sub:@"Три слота для наборов настроек" page:[VGProfilesPage class]],
        [self navRowSymbol:@"archivebox.fill" color:VGHex(0x4CAF50) title:@"Резервная копия"
                       sub:@"Копирование и сброс настроек" page:[VGBackupPage class]],
        [self navRowSymbol:@"hourglass" color:VGHex(0xE5533D) title:@"Скоро"
                       sub:@"Планы на версию 1.0" page:[VGSoonPage class]],
        [self navRowSymbol:@"info.circle.fill" color:VGHex(0x8E96A3) title:@"О твике"
                       sub:@"Версия, приветствие" page:[VGAboutPage class]],
    ];
    [normal addArrangedSubview:[self cardWithRows:rows3]];
}

- (void)searchChanged:(UITextField *)tf {
    NSString *q = [[tf.text stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceCharacterSet]] lowercaseString];
    for (UIView *v in [self.resultsStack.arrangedSubviews copy]) {
        [self.resultsStack removeArrangedSubview:v];
        [v removeFromSuperview];
    }
    if (!q.length) {
        self.normalStack.hidden = NO;
        self.resultsStack.hidden = YES;
        return;
    }
    NSMutableArray *rows = [NSMutableArray array];
    for (NSArray *e in [self searchIndex]) {
        NSString *hay = [[NSString stringWithFormat:@"%@ %@ %@", e[0], e[1], e[5]] lowercaseString];
        if ([hay containsString:q]) {
            [rows addObject:[self navRowSymbol:e[3] color:VGHex([e[4] unsignedIntValue])
                                         title:e[0] sub:e[1] page:e[2]]];
        }
    }
    if (rows.count) [self.resultsStack addArrangedSubview:[self cardWithRows:rows]];
    else [self.resultsStack addArrangedSubview:[self hintLabel:@"Ничего не найдено"]];
    self.normalStack.hidden = YES;
    self.resultsStack.hidden = NO;
}

- (BOOL)textFieldShouldReturn:(UITextField *)tf { [tf resignFirstResponder]; return YES; }

@end
``` 