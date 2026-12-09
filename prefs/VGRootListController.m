#import <Preferences/PSListController.h> #import <UIKit/UIKit.h> #import <PhotosUI/PhotosUI.h> #import <spawn.h> #import <rootless.h>

#define PREFS_ID @"com.yourname.voidglass" #define PREFS_NOTE CFSTR("com.yourname.voidglass/prefschanged")

static UIColor \*VGHex(uint32_t h) { return \[UIColor colorWithRed:((h >> 16) & 0xFF) / 255.0 green:((h >> 8) & 0xFF) / 255.0 blue:(h & 0xFF) / 255.0 alpha:1.0\]; }

static UIImage \*VGFit(UIImage \*img, CGSize size) { CGFloat k = MAX(size.width / img.size.width, size.height / img.size.height); CGSize d = CGSizeMake(img.size.width \* k, img.size.height \* k); UIGraphicsImageRenderer \*r = \[\[UIGraphicsImageRenderer alloc\] initWithSize:size\]; return \[r imageWithActions:^(UIGraphicsImageRendererContext \*ctx) { \[img drawInRect:CGRectMake((size.width - d.width) / 2, (size.height - d.height) / 2, d.width, d.height)\]; }\]; }

static NSDictionary \*VGDefaults(void) { return @{ @"iconStyle": @3, @"iconSize": @1, @"blurLevel": @0, @"hideLabels": @YES, @"glassDock": @YES, @"editPanel": @YES, @"glintEnabled": @YES, @"folderGlass": @YES, @"ccGlass": @YES, @"volumeGlass": @YES, @"lockGlass": @YES, @"lockClock": @YES, @"lockFont": @NO, @"lockWeight": @0.3, @"hue": @0.6, @"brightness": @0.65, @"glintStrength": @0.7, @"bgMode": @0, @"bgPreset": @0, @"bgHue": @0.6, @"searchPill": @YES, @"swipeBlur": @YES, @"swipeBlurStrength": @0.7, @"glintAnim": @1, @"glassSat": @1.6, @"glassTint": @NO, @"glassShadow": @YES, @"launchAnim": @1, @"pageFx": @0, @"pressAnim": @YES, @"ripple": @YES, @"bgAnimated": @NO, @"iconCorner": @0.2237, @"iconAlpha": @1.0, @"hideDock": @NO }; }

@interface VGGradientView : UIView @end

@implementation VGGradientView + (Class)layerClass { return \[CAGradientLayer class\]; } @end

@interface VGPageController : PSViewController @property (nonatomic, strong) NSUserDefaults \*defs; @property (nonatomic, strong) VGGradientView \*brightGradient; - (NSString \*)pageTitle; - (void)buildContent:(UIStackView \*)stack; @end

@implementation VGPageController

- (NSString \*)pageTitle { return @"Настройки"; }

- (void)buildContent:(UIStackView \*)stack { }

- (void)viewDidLoad { \[super viewDidLoad\];

self.overrideUserInterfaceStyle = UIUserInterfaceStyleDark; self.view.backgroundColor = VGHex(0x121214);

self.defs = \[\[NSUserDefaults alloc\] initWithSuiteName:PREFS_ID\]; \[self.defs registerDefaults:VGDefaults()\];

UIScrollView \*scroll = \[\[UIScrollView alloc\] initWithFrame:self.view.bounds\]; scroll.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight; scroll.alwaysBounceVertical = YES; scroll.keyboardDismissMode = UIScrollViewKeyboardDismissModeOnDrag; \[self.view addSubview:scroll\];

UIStackView \*stack = \[\[UIStackView alloc\] init\]; stack.axis = UILayoutConstraintAxisVertical; stack.spacing = 14; stack.translatesAutoresizingMaskIntoConstraints = NO; \[scroll addSubview:stack\];

\[NSLayoutConstraint activateConstraints:@\[ \[stack.topAnchor constraintEqualToAnchor:scroll.contentLayoutGuide.topAnchor constant:8\], \[stack.bottomAnchor constraintEqualToAnchor:scroll.contentLayoutGuide.bottomAnchor constant:-40\], \[stack.leadingAnchor constraintEqualToAnchor:scroll.frameLayoutGuide.leadingAnchor constant:16\], \[stack.trailingAnchor constraintEqualToAnchor:scroll.frameLayoutGuide.trailingAnchor constant:-16\] \]\];

UILabel \*title = \[\[UILabel alloc\] init\]; title.text = \[self pageTitle\]; title.textColor = UIColor.whiteColor; title.font = \[UIFont systemFontOfSize:36 weight:UIFontWeightBold\]; \[stack addArrangedSubview:title\];

\[self buildContent:stack\];

UIButton \*btn = \[UIButton buttonWithType:UIButtonTypeSystem\]; \[btn setTitle:@"Применить (респринг)" forState:UIControlStateNormal\]; \[btn setTitleColor:UIColor.whiteColor forState:UIControlStateNormal\]; btn.titleLabel.font = \[UIFont systemFontOfSize:17 weight:UIFontWeightSemibold\]; btn.backgroundColor = VGHex(0x0A84FF); btn.layer.cornerRadius = 26; btn.layer.cornerCurve = kCACornerCurveContinuous; \[btn addTarget:self action:@selector(respring) forControlEvents:UIControlEventTouchUpInside\]; \[btn.heightAnchor constraintEqualToConstant:52\].active = YES; \[stack addArrangedSubview:btn\]; }

- (UILabel \*)sectionLabel:(NSString \*)text { UILabel \*l = \[\[UILabel alloc\] init\]; l.text = text; l.textColor = VGHex(0xBDBDC7); l.font = \[UIFont systemFontOfSize:14 weight:UIFontWeightSemibold\]; return l; }

- (UILabel \*)hintLabel:(NSString \*)text { UILabel \*l = \[\[UILabel alloc\] init\]; l.text = text; l.textColor = VGHex(0x9A9AA5); l.font = \[UIFont systemFontOfSize:13\]; l.numberOfLines = 0; return l; }

- (UIView \*)cardWithRows:(NSArray<UIView \*> \*)rows { UIView \*card = \[\[UIView alloc\] init\]; card.backgroundColor = VGHex(0x202125); card.layer.cornerRadius = 28; card.layer.cornerCurve = kCACornerCurveContinuous;

UIStackView \*s = \[\[UIStackView alloc\] initWithArrangedSubviews:rows\]; s.axis = UILayoutConstraintAxisVertical; s.spacing = 18; s.translatesAutoresizingMaskIntoConstraints = NO; \[card addSubview:s\];

\[NSLayoutConstraint activateConstraints:@\[ \[s.topAnchor constraintEqualToAnchor:card.topAnchor constant:18\], \[s.bottomAnchor constraintEqualToAnchor:card.bottomAnchor constant:-18\], \[s.leadingAnchor constraintEqualToAnchor:card.leadingAnchor constant:18\], \[s.trailingAnchor constraintEqualToAnchor:card.trailingAnchor constant:-18\] \]\];

return card; }

- (UIView \*)iconWithSymbol:(NSString \*)sym color:(UIColor \*)color size:(CGFloat)size { UIView \*box = \[\[UIView alloc\] init\]; box.backgroundColor = color; box.layer.cornerRadius = size \* 0.3; box.layer.cornerCurve = kCACornerCurveContinuous; \[box.widthAnchor constraintEqualToConstant:size\].active = YES; \[box.heightAnchor constraintEqualToConstant:size\].active = YES;

UIImageSymbolConfiguration \*cfg = \[UIImageSymbolConfiguration configurationWithPointSize:size \* 0.5 weight:UIImageSymbolWeightMedium\];

UIImageView \*iv = \[\[UIImageView alloc\] initWithImage: \[UIImage systemImageNamed:sym withConfiguration:cfg\]\]; iv.tintColor = UIColor.whiteColor; iv.contentMode = UIViewContentModeCenter; iv.translatesAutoresizingMaskIntoConstraints = NO; \[box addSubview:iv\];

\[NSLayoutConstraint activateConstraints:@\[ \[iv.centerXAnchor constraintEqualToAnchor:box.centerXAnchor\], \[iv.centerYAnchor constraintEqualToAnchor:box.centerYAnchor\] \]\];

return box; }

- (UIView \*)rowWithSymbol:(NSString \*)sym color:(UIColor \*)color size:(CGFloat)size title:(NSString \*)title sub:(NSString \*)sub accessory:(UIView \*)acc { UILabel \*t = \[\[UILabel alloc\] init\]; t.text = title; t.textColor = UIColor.whiteColor; t.font = \[UIFont systemFontOfSize:(size > 44 ? 22 : 17) weight:(size > 44 ? UIFontWeightBold : UIFontWeightRegular)\]; t.numberOfLines = 0;

UIStackView \*labels = \[\[UIStackView alloc\] initWithArrangedSubviews:@\[t\]\]; labels.axis = UILayoutConstraintAxisVertical; labels.spacing = 2;

if (sub) { UILabel \*s = \[\[UILabel alloc\] init\]; s.text = sub; s.textColor = VGHex(0x9A9AA5); s.font = \[UIFont systemFontOfSize:14\]; s.numberOfLines = 0; \[labels addArrangedSubview:s\]; }

UIStackView \*h = \[\[UIStackView alloc\] init\]; h.axis = UILayoutConstraintAxisHorizontal; h.alignment = UIStackViewAlignmentCenter; h.spacing = 14; \[h addArrangedSubview:\[self iconWithSymbol:sym color:color size:size\]\]; \[h addArrangedSubview:labels\];

if (acc) { \[acc setContentHuggingPriority:UILayoutPriorityRequired forAxis:UILayoutConstraintAxisHorizontal\]; \[h addArrangedSubview:acc\]; }

return h; }

- (UIView \*)switchRowSymbol:(NSString \*)sym color:(UIColor \*)color title:(NSString \*)title sub:(NSString \*)sub key:(NSString \*)key { UISwitch \*sw = \[\[UISwitch alloc\] init\]; sw.onTintColor = VGHex(0x0A84FF); sw.on = \[self.defs boolForKey:key\]; sw.accessibilityIdentifier = key; \[sw addTarget:self action:@selector(switchChanged:) forControlEvents:UIControlEventValueChanged\];

return \[self rowWithSymbol:sym color:color size:40 title:title sub:sub accessory:sw\]; }

- (UIView \*)navRowSymbol:(NSString \*)sym color:(UIColor \*)color title:(NSString \*)title sub:(NSString \*)sub page:(Class)page { UIImageSymbolConfiguration \*cfg = \[UIImageSymbolConfiguration configurationWithPointSize:16 weight:UIImageSymbolWeightSemibold\];

UIImageView \*chev = \[\[UIImageView alloc\] initWithImage: \[UIImage systemImageNamed:@"chevron.right" withConfiguration:cfg\]\]; chev.tintColor = UIColor.whiteColor;

UIView \*row = \[self rowWithSymbol:sym color:color size:40 title:title sub:sub accessory:chev\];

row.accessibilityIdentifier = NSStringFromClass(page); \[row addGestureRecognizer:\[\[UITapGestureRecognizer alloc\] initWithTarget:self action:@selector(navTapped:)\]\];

return row; }

- (UIView \*)segmentRowSymbol:(NSString \*)sym color:(UIColor \*)color title:(NSString \*)title items:(NSArray<NSString \*> \*)items key:(NSString \*)key { UIView \*head = \[self rowWithSymbol:sym color:color size:40 title:title sub:nil accessory:nil\];

UISegmentedControl \*sc = \[\[UISegmentedControl alloc\] initWithItems:items\]; sc.selectedSegmentIndex = \[self.defs integerForKey:key\]; sc.accessibilityIdentifier = key; sc.backgroundColor = VGHex(0x2E2F36); sc.selectedSegmentTintColor = VGHex(0x5A5B66);

NSDictionary \*a = @{ NSForegroundColorAttributeName: UIColor.whiteColor, NSFontAttributeName: \[UIFont systemFontOfSize:11 weight:UIFontWeightSemibold\] };

\[sc setTitleTextAttributes:a forState:UIControlStateNormal\]; \[sc setTitleTextAttributes:a forState:UIControlStateSelected\]; \[sc addTarget:self action:@selector(segChanged:) forControlEvents:UIControlEventValueChanged\]; \[sc.heightAnchor constraintEqualToConstant:36\].active = YES;

UIStackView \*col = \[\[UIStackView alloc\] initWithArrangedSubviews:@\[head, sc\]\]; col.axis = UILayoutConstraintAxisVertical; col.spacing = 12;

return col; }

- (UIView \*)linkRowSymbol:(NSString \*)sym color:(UIColor \*)color title:(NSString \*)title sub:(NSString \*)sub url:(NSString \*)url { UIImageSymbolConfiguration \*cfg = \[UIImageSymbolConfiguration configurationWithPointSize:16 weight:UIImageSymbolWeightSemibold\];

UIImageView \*chev = \[\[UIImageView alloc\] initWithImage: \[UIImage systemImageNamed:@"arrow.up.right" withConfiguration:cfg\]\]; chev.tintColor = UIColor.whiteColor;

UIView \*row = \[self rowWithSymbol:sym color:color size:40 title:title sub:sub accessory:chev\];

row.accessibilityIdentifier = \[@"url:" stringByAppendingString:url\]; \[row addGestureRecognizer:\[\[UITapGestureRecognizer alloc\] initWithTarget:self action:@selector(navTapped:)\]\];

return row; }

- (UIView \*)actionRowSymbol:(NSString \*)sym color:(UIColor \*)color title:(NSString \*)title sub:(NSString \*)sub action:(SEL)action { UIView \*row = \[self rowWithSymbol:sym color:color size:40 title:title sub:sub accessory:nil\];

\[row addGestureRecognizer:\[\[UITapGestureRecognizer alloc\] initWithTarget:self action:action\]\];

return row; }

- (UIView \*)sliderRowSymbol:(NSString \*)sym color:(UIColor \*)color title:(NSString \*)title key:(NSString \*)key min:(float)mn max:(float)mx { UIView \*head = \[self rowWithSymbol:sym color:color size:40 title:title sub:nil accessory:nil\];

VGGradientView \*grad = \[\[VGGradientView alloc\] init\]; grad.layer.cornerRadius = 16; grad.clipsToBounds = YES;

CAGradientLayer \*gl = (CAGradientLayer \*)grad.layer; gl.startPoint = CGPointMake(0, 0.5); gl.endPoint = CGPointMake(1, 0.5);

if (\[key isEqualToString:@"hue"\]) { NSMutableArray \*cols = \[NSMutableArray array\]; for (int i = 0; i <= 12; i++) { \[cols addObject:(id)\[UIColor colorWithHue:i / 12.0 saturation:0.85 brightness:1 alpha:1\].CGColor\]; } gl.colors = cols; } else if (\[key isEqualToString:@"brightness"\]) { self.brightGradient = grad; \[self updateBrightGradient\]; } else { gl.colors = @\[ (id)VGHex(0x3A3B42).CGColor, (id)VGHex(0xF2F2F7).CGColor \]; }

UISlider \*sl = \[\[UISlider alloc\] init\]; sl.minimumValue = mn; sl.maximumValue = mx; sl.value = \[self.defs floatForKey:key\]; sl.accessibilityIdentifier = key; sl.minimumTrackTintColor = UIColor.clearColor; sl.maximumTrackTintColor = UIColor.clearColor;

\[sl setMinimumTrackImage:\[UIImage new\] forState:UIControlStateNormal\]; \[sl setMaximumTrackImage:\[UIImage new\] forState:UIControlStateNormal\]; \[sl setThumbImage:VGThumb() forState:UIControlStateNormal\]; \[sl setThumbImage:VGThumb() forState:UIControlStateHighlighted\];

\[sl addTarget:self action:@selector(sliderChanged:) forControlEvents:UIControlEventValueChanged\];

UIView \*wrap = \[\[UIView alloc\] init\]; \[wrap.heightAnchor constraintEqualToConstant:32\].active = YES;

grad.translatesAutoresizingMaskIntoConstraints = NO; sl.translatesAutoresizingMaskIntoConstraints = NO; \[wrap addSubview:grad\]; \[wrap addSubview:sl\];

\[NSLayoutConstraint activateConstraints:@\[ \[grad.topAnchor constraintEqualToAnchor:wrap.topAnchor\], \[grad.bottomAnchor constraintEqualToAnchor:wrap.bottomAnchor\], \[grad.leadingAnchor constraintEqualToAnchor:wrap.leadingAnchor\], \[grad.trailingAnchor constraintEqualToAnchor:wrap.trailingAnchor\], \[sl.topAnchor constraintEqualToAnchor:wrap.topAnchor\], \[sl.bottomAnchor constraintEqualToAnchor:wrap.bottomAnchor\], \[sl.leadingAnchor constraintEqualToAnchor:wrap.leadingAnchor\], \[sl.trailingAnchor constraintEqualToAnchor:wrap.trailingAnchor\] \]\];

UIStackView \*col = \[\[UIStackView alloc\] initWithArrangedSubviews:@\[head, wrap\]\]; col.axis = UILayoutConstraintAxisVertical; col.spacing = 12;

return col; }

- (void)updateBrightGradient { if (!self.brightGradient) return;

CGFloat h = \[self.defs floatForKey:@"hue"\]; CAGradientLayer \*gl = (CAGradientLayer \*)self.brightGradient.layer;

gl.colors = @\[ (id)\[UIColor colorWithHue:h saturation:0.7 brightness:0.2 alpha:1\].CGColor, (id)\[UIColor colorWithHue:h saturation:0.7 brightness:1.0 alpha:1\].CGColor \]; }

- (void)notifyTweak { CFNotificationCenterPostNotification( CFNotificationCenterGetDarwinNotifyCenter(), PREFS_NOTE, NULL, NULL, YES ); }

- (void)switchChanged:(UISwitch \*)sw { \[self.defs setBool:sw.isOn forKey:sw.accessibilityIdentifier\]; \[self notifyTweak\]; }

- (void)sliderChanged:(UISlider \*)sl { \[self.defs setFloat:sl.value forKey:sl.accessibilityIdentifier\];

if (\[sl.accessibilityIdentifier isEqualToString:@"hue"\]) { \[self updateBrightGradient\]; }

\[self notifyTweak\]; }

- (void)segChanged:(UISegmentedControl \*)sc { \[self.defs setInteger:sc.selectedSegmentIndex forKey:sc.accessibilityIdentifier\]; \[self notifyTweak\]; }

- (void)navTapped:(UITapGestureRecognizer \*)g { NSString \*ident = g.view.accessibilityIdentifier;

if (\[ident hasPrefix:@"url:"\]) { NSURL \*u = \[NSURL URLWithString:\[ident substringFromIndex:4\]\]; if (u) { \[\[UIApplication sharedApplication\] openURL:u options:@{} completionHandler:nil\]; } return; }

Class c = NSClassFromString(ident); if (!c) return;

UIViewController \*vc = \[\[c alloc\] init\]; \[self.navigationController pushViewController:vc animated:YES\]; }

- (void)respring { pid_t pid; const char \*args\[\] = { "sbreload", NULL };

posix_spawn(&pid, ROOT_PATH("/usr/bin/sbreload"), NULL, NULL, (char \*const \*)args, NULL); }

@end

@interface VGHomePage : VGPageController @end

@implementation VGHomePage

- (NSString \*)pageTitle { return @"Главный экран"; }

- (void)buildContent:(UIStackView \*)stack { UIView \*a = \[self switchRowSymbol:@"eye.slash.fill" color:VGHex(0x2DA57A) title:@"Скрыть подписи иконок" sub:nil key:@"hideLabels"\];

UIView \*b = \[self switchRowSymbol:@"slider.horizontal.3" color:VGHex(0x7B61FF) title:@"Панель в режиме редактирования" sub:@"Кнопки внизу при зажатии пустого места" key:@"editPanel"\];

UIView \*c = \[self switchRowSymbol:@"magnifyingglass" color:VGHex(0x4A7DFF) title:@"Поиск вместо точек" sub:@"Пилюля «Поиск» и кнопка Siri над доком" key:@"searchPill"\];

\[stack addArrangedSubview:\[self cardWithRows:@\[a, b, c\]\]\];

UIView \*cr = \[self sliderRowSymbol:@"app.fill" color:VGHex(0xE0A030) title:@"Скругление иконок" key:@"iconCorner" min:0.0 max:0.5\];

UIView \*al = \[self sliderRowSymbol:@"circle.dashed" color:VGHex(0x4A7DFF) title:@"Прозрачность иконок" key:@"iconAlpha" min:0.3 max:1.0\];

\[stack addArrangedSubview:\[self cardWithRows:@\[cr, al\]\]\];

\[stack addArrangedSubview:\[self hintLabel: @"Скругление: слева квадрат, справа круг. По умолчанию как в iOS."\]\];

UIView \*hd = \[self switchRowSymbol:@"dock.rectangle" color:VGHex(0x8E96A3) title:@"Скрыть док" sub:@"Иконки из дока станут недоступны" key:@"hideDock"\];

\[stack addArrangedSubview:\[self cardWithRows:@\[hd\]\]\]; }

@end

@interface VGIconsPage : VGPageController @end

@implementation VGIconsPage

- (NSString \*)pageTitle { return @"Иконки"; }

- (void)buildContent:(UIStackView \*)stack { UIView \*st = \[self segmentRowSymbol:@"paintpalette.fill" color:VGHex(0x7B61FF) title:@"Стиль иконок" items:@\[@"Красочный", @"Тёмный", @"Прозрачный", @"Тонированный"\] key:@"iconStyle"\];

\[stack addArrangedSubview:\[self cardWithRows:@\[st\]\]\];

UIView \*h = \[self sliderRowSymbol:@"eyedropper" color:VGHex(0x4A7DFF) title:@"Оттенок" key:@"hue" min:0 max:1\];

UIView \*br = \[self sliderRowSymbol:@"sun.max.fill" color:VGHex(0x4A7DFF) title:@"Яркость" key:@"brightness" min:0.2 max:1\];

\[stack addArrangedSubview:\[self cardWithRows:@\[h, br\]\]\];

\[stack addArrangedSubview:\[self hintLabel: @"Оттенок и яркость работают в стиле «Тонированный» и красят часы на экране блокировки. Изменения применяются сразу."\]\];

UIView \*sz = \[self segmentRowSymbol:@"arrow.up.left.and.arrow.down.right" color:VGHex(0x2DA57A) title:@"Размер иконок" items:@\[@"Маленький", @"Средний", @"Большой", @"Огромный"\] key:@"iconSize"\];

\[stack addArrangedSubview:\[self cardWithRows:@\[sz\]\]\]; }

@end

@interface VGGlintPage : VGPageController @end

@implementation VGGlintPage

- (NSString \*)pageTitle { return @"Блик"; }

- (void)buildContent:(UIStackView \*)stack { UIView \*a = \[self switchRowSymbol:@"sparkles" color:VGHex(0xE0A030) title:@"Блик и светящаяся кромка" sub:@"Эффект «жидкого стекла» на иконках, доке и панелях" key:@"glintEnabled"\];

UIView \*b = \[self sliderRowSymbol:@"circle.lefthalf.filled" color:VGHex(0xE0A030) title:@"Сила блика" key:@"glintStrength" min:0.1 max:1\];

\[stack addArrangedSubview:\[self cardWithRows:@\[a, b\]\]\];

UIView \*an = \[self segmentRowSymbol:@"wand.and.stars" color:VGHex(0x7B61FF) title:@"Анимация блика" items:@\[@"Выкл", @"Мерцание", @"Пульс", @"Дыхание"\] key:@"glintAnim"\];

\[stack addArrangedSubview:\[self cardWithRows:@\[an\]\]\];

UIView \*sat = \[self sliderRowSymbol:@"drop.fill" color:VGHex(0x4A7DFF) title:@"Насыщенность стекла" key:@"glassSat" min:1.0 max:2.4\];

UIView \*tint = \[self switchRowSymbol:@"paintbrush.fill" color:VGHex(0x7B61FF) title:@"Цветное стекло" sub:@"Окрашивает стекло в оттенок иконок" key:@"glassTint"\];

UIView \*sh = \[self switchRowSymbol:@"shadow" color:VGHex(0x8E96A3) title:@"Мягкая тень" sub:@"Под доком" key:@"glassShadow"\];

\[stack addArrangedSubview:\[self cardWithRows:@\[sat, tint, sh\]\]\];

\[stack addArrangedSubview:\[self hintLabel: @"Идеи анимированного блика, тени и тонировки взяты из LiquidGlassKit (MIT, Muhittin Camdali). Настоящего преломления света на iOS 15 нет."\]\]; }

@end

@interface VGAppearancePage : VGPageController @end

@implementation VGAppearancePage

- (NSString \*)pageTitle { return @"Внешний вид"; }

- (void)buildContent:(UIStackView \*)stack { UIView \*bl = \[self segmentRowSymbol:@"drop.fill" color:VGHex(0x4A7DFF) title:@"Размытие" items:@\[@"Лёгкое", @"Среднее", @"Сильное", @"Макс."\] key:@"blurLevel"\];

\[stack addArrangedSubview:\[self cardWithRows:@\[bl\]\]\];

UIView \*a = \[self switchRowSymbol:@"square.grid.2x2.fill" color:VGHex(0x4A7DFF) title:@"Стеклянный док" sub:nil key:@"glassDock"\];

UIView \*b = \[self switchRowSymbol:@"folder.fill" color:VGHex(0x4A7DFF) title:@"Стеклянные папки" sub:nil key:@"folderGlass"\];

\[stack addArrangedSubview:\[self cardWithRows:@\[a, b\]\]\];

UIView \*sw = \[self switchRowSymbol:@"square.stack.3d.down.right.fill" color:VGHex(0x7B61FF) title:@"Размытие при листании" sub:@"Страницы размываются, пока ты листаешь" key:@"swipeBlur"\];

UIView \*sws = \[self sliderRowSymbol:@"circle.lefthalf.filled" color:VGHex(0x7B61FF) title:@"Сила размытия" key:@"swipeBlurStrength" min:0.2 max:1\];

\[stack addArrangedSubview:\[self cardWithRows:@\[sw, sws\]\]\]; }

@end

@interface VGControlCenterPage : VGPageController @end

@implementation VGControlCenterPage

- (NSString \*)pageTitle { return @"Центр управления"; }

- (void)buildContent:(UIStackView \*)stack { UIView \*a = \[self switchRowSymbol:@"switch.2" color:VGHex(0x1E8E94) title:@"Стеклянные плитки" sub:@"Блик и кромка на модулях Центра управления" key:@"ccGlass"\];

\[stack addArrangedSubview:\[self cardWithRows:@\[a\]\]\]; }

@end

@interface VGVolumePage : VGPageController @end

@implementation VGVolumePage

- (NSString \*)pageTitle { return @"Панель громкости"; }

- (void)buildContent:(UIStackView \*)stack { UIView \*a = \[self switchRowSymbol:@"speaker.wave.2.fill" color:VGHex(0xE5533D) title:@"Стеклянная панель громкости" sub:nil key:@"volumeGlass"\];

\[stack addArrangedSubview:\[self cardWithRows:@\[a\]\]\]; }

@end

@interface VGLockPage : VGPageController @end

@implementation VGLockPage

- (NSString \*)pageTitle { return @"Экран блокировки"; }

- (void)buildContent:(UIStackView \*)stack { UIView \*a = \[self switchRowSymbol:@"lock.fill" color:VGHex(0x4A7DFF) title:@"Стеклянный экран блокировки" sub:@"Эффект стекла для элементов экрана блокировки" key:@"lockGlass"\];

UIView \*b = \[self switchRowSymbol:@"clock.fill" color:VGHex(0x7B61FF) title:@"Настраиваемые часы" sub:@"Изменение оформления часов" key:@"lockClock"\];

UIView \*c = \[self switchRowSymbol:@"textformat" color:VGHex(0xE0A030) title:@"Жирный шрифт часов" sub:nil key:@"lockFont"\];

UIView \*w = \[self sliderRowSymbol:@"bold" color:VGHex(0xE0A030) title:@"Толщина часов" key:@"lockWeight" min:0.1 max:1\];

\[stack addArrangedSubview:\[self cardWithRows:@\[a, b, c, w\]\]\]; }

@end

@interface VGAnimationPage : VGPageController @end

@implementation VGAnimationPage

- (NSString \*)pageTitle { return @"Анимации"; }

- (void)buildContent:(UIStackView \*)stack { UIView \*a = \[self segmentRowSymbol:@"sparkles" color:VGHex(0x7B61FF) title:@"Анимация открытия приложений" items:@\[@"Выкл", @"Плавная", @"Пружина", @"Быстрая"\] key:@"launchAnim"\];

UIView \*b = \[self segmentRowSymbol:@"rectangle.3.group" color:VGHex(0x4A7DFF) title:@"Переходы страниц" items:@\[@"Обычные", @"Плавные", @"Стекло", @"Масштаб"\] key:@"pageFx"\];

UIView \*c = \[self switchRowSymbol:@"hand.tap.fill" color:VGHex(0x2DA57A) title:@"Анимация нажатия" sub:nil key:@"pressAnim"\];

UIView \*d = \[self switchRowSymbol:@"circle.dotted" color:VGHex(0xE0A030) title:@"Эффект касания" sub:@"Визуальный отклик при нажатии" key:@"ripple"\];

\[stack addArrangedSubview:\[self cardWithRows:@\[a, b, c, d\]\]\]; }

@end

@interface VGBackgroundPage : VGPageController @end

@implementation VGBackgroundPage

- (NSString \*)pageTitle { return @"Фон"; }

- (void)buildContent:(UIStackView \*)stack { UIView \*mode = \[self segmentRowSymbol:@"photo.fill" color:VGHex(0x4A7DFF) title:@"Источник фона" items:@\[@"Обои", @"Цвет", @"Градиент"\] key:@"bgMode"\];

UIView \*preset = \[self segmentRowSymbol:@"square.grid.2x2.fill" color:VGHex(0x7B61FF) title:@"Пресет" items:@\[@"Оригинал", @"Тёмный", @"Светлый", @"Анимированный"\] key:@"bgPreset"\];

UIView \*hue = \[self sliderRowSymbol:@"eyedropper" color:VGHex(0xE0A030) title:@"Цвет фона" key:@"bgHue" min:0 max:1\];

UIView \*animated = \[self switchRowSymbol:@"sparkles" color:VGHex(0x7B61FF) title:@"Анимированный фон" sub:@"Если поддерживается выбранным режимом" key:@"bgAnimated"\];

\[stack addArrangedSubview:\[self cardWithRows:@\[mode, preset, hue, animated\]\]\]; }

@end

@interface VGRootListController : PSListController @end

@implementation VGRootListController

- (NSArray \*)specifiers { if (!_specifiers) { NSMutableArray \*specs = \[NSMutableArray array\];

PSSpecifier \*main = \[PSSpecifier preferenceSpecifierNamed:@"Главный экран" target:self set:nil get:nil detail:VGHomePage.class cell:PSLinkCell edit:nil\]; \[specs addObject:main\];

PSSpecifier \*icons = \[PSSpecifier preferenceSpecifierNamed:@"Иконки" target:self set:nil get:nil detail:VGIconsPage.class cell:PSLinkCell edit:nil\]; \[specs addObject:icons\];

PSSpecifier \*appearance = \[PSSpecifier preferenceSpecifierNamed:@"Внешний вид" target:self set:nil get:nil detail:VGAppearancePage.class cell:PSLinkCell edit:nil\]; \[specs addObject:appearance\];

PSSpecifier \*glint = \[PSSpecifier preferenceSpecifierNamed:@"Блик" target:self set:nil get:nil detail:VGGlintPage.class cell:PSLinkCell edit:nil\]; \[specs addObject:glint\];

PSSpecifier \*cc = \[PSSpecifier preferenceSpecifierNamed:@"Центр управления" target:self set:nil get:nil detail:VGControlCenterPage.class cell:PSLinkCell edit:nil\]; \[specs addObject:cc\];

PSSpecifier \*volume = \[PSSpecifier preferenceSpecifierNamed:@"Панель громкости" target:self set:nil get:nil detail:VGVolumePage.class cell:PSLinkCell edit:nil\]; \[specs addObject:volume\];

PSSpecifier \*lock = \[PSSpecifier preferenceSpecifierNamed:@"Экран блокировки" target:self set:nil get:nil detail:VGLockPage.class cell:PSLinkCell edit:nil\]; \[specs addObject:lock\];

PSSpecifier \*animation = \[PSSpecifier preferenceSpecifierNamed:@"Анимации" target:self set:nil get:nil detail:VGAnimationPage.class cell:PSLinkCell edit:nil\]; \[specs addObject:animation\];

PSSpecifier \*background = \[PSSpecifier preferenceSpecifierNamed:@"Фон" target:self set:nil get:nil detail:VGBackgroundPage.class cell:PSLinkCell edit:nil\]; \[specs addObject:background\];

_specifiers = specs; }

return _specifiers; }

- (void)viewDidLoad { \[super viewDidLoad\]; self.title = @"VoidGlass"; self.view.backgroundColor = VGHex(0x121214); }

@end
