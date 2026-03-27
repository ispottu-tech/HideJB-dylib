#import <UIKit/UIKit.h>
#import <objc/runtime.h>

// ═══════════════════════════════════════════════════════════════════════════════
//  HideJB Floating Control Panel
//  - AssistiveTouch-style floating button
//  - Expandable panel with toggle switches for each bypass category
//  - Draggable, auto-snaps to screen edges
//  - Minimizes/maximizes on tap
// ═══════════════════════════════════════════════════════════════════════════════

extern void HideJB_setEnabled(BOOL e);
extern void HideJB_setFileChecks(BOOL e);
extern void HideJB_setURLSchemes(BOOL e);
extern void HideJB_setDyld(BOOL e);
extern void HideJB_setSandbox(BOOL e);
extern void HideJB_setSysctl(BOOL e);
extern void HideJB_setEnvVars(BOOL e);
extern void HideJB_setDlopen(BOOL e);
extern void HideJB_setSymlinks(BOOL e);
extern void HideJB_setRootFS(BOOL e);
extern void HideJB_setProc(BOOL e);
extern void HideJB_setObjCRuntime(BOOL e);
extern void HideJB_setNetwork(BOOL e);
extern void HideJB_setMachKernel(BOOL e);
extern void HideJB_setServerSide(BOOL e);
extern void HideJB_setAntiTerm(BOOL e);
extern void HideJB_setJBLibs(BOOL e);

extern BOOL HideJB_isEnabled(void);
extern BOOL HideJB_fileChecksOn(void);
extern BOOL HideJB_urlSchemesOn(void);
extern BOOL HideJB_dyldOn(void);
extern BOOL HideJB_sandboxOn(void);
extern BOOL HideJB_sysctlOn(void);
extern BOOL HideJB_envVarsOn(void);
extern BOOL HideJB_dlopenOn(void);
extern BOOL HideJB_symlinksOn(void);
extern BOOL HideJB_rootFSOn(void);
extern BOOL HideJB_procOn(void);
extern BOOL HideJB_objcRuntimeOn(void);
extern BOOL HideJB_networkOn(void);
extern BOOL HideJB_machKernelOn(void);
extern BOOL HideJB_serverSideOn(void);
extern BOOL HideJB_antiTermOn(void);
extern BOOL HideJB_jbLibsOn(void);

// ─── Floating Button ─────────────────────────────────────────────────────────

@interface HideJBFloatingButton : UIView <UIGestureRecognizerDelegate>
@property (nonatomic, strong) UILabel *iconLabel;
@property (nonatomic, strong) UIView *statusDot;
@property (nonatomic, assign) CGPoint lastCenter;
@property (nonatomic, assign) BOOL isDragging;
@end

@implementation HideJBFloatingButton

- (instancetype)init {
    self = [super initWithFrame:CGRectMake(0, 0, 50, 50)];
    if (self) {
        self.backgroundColor = [UIColor colorWithRed:0.1 green:0.1 blue:0.15 alpha:0.95];
        self.layer.cornerRadius = 25;
        self.layer.borderWidth = 2;
        self.layer.borderColor = [UIColor colorWithRed:0.0 green:0.9 blue:0.7 alpha:1.0].CGColor;
        self.layer.shadowColor = [UIColor colorWithRed:0.0 green:0.9 blue:0.7 alpha:0.5].CGColor;
        self.layer.shadowOffset = CGSizeMake(0, 2);
        self.layer.shadowRadius = 8;
        self.layer.shadowOpacity = 0.8;
        self.clipsToBounds = NO;
        
        _iconLabel = [[UILabel alloc] initWithFrame:CGRectMake(0, 0, 50, 50)];
        _iconLabel.text = @"🛡️";
        _iconLabel.font = [UIFont systemFontOfSize:24];
        _iconLabel.textAlignment = NSTextAlignmentCenter;
        [self addSubview:_iconLabel];
        
        _statusDot = [[UIView alloc] initWithFrame:CGRectMake(36, 2, 12, 12)];
        _statusDot.backgroundColor = [UIColor colorWithRed:0.0 green:1.0 blue:0.5 alpha:1.0];
        _statusDot.layer.cornerRadius = 6;
        [self addSubview:_statusDot];
        
        UIPanGestureRecognizer *pan = [[UIPanGestureRecognizer alloc] initWithTarget:self action:@selector(handlePan:)];
        pan.minimumNumberOfTouches = 1;
        pan.delegate = self;
        [self addGestureRecognizer:pan];
    }
    return self;
}

- (BOOL)gestureRecognizer:(UIGestureRecognizer *)gestureRecognizer shouldRecognizeSimultaneouslyWithGestureRecognizer:(UIGestureRecognizer *)otherGestureRecognizer {
    return YES;
}

- (void)handlePan:(UIPanGestureRecognizer *)gesture {
    UIView *superview = self.superview;
    if (!superview) return;
    
    CGPoint translation = [gesture translationInView:superview];
    
    if (gesture.state == UIGestureRecognizerStateBegan) {
        _lastCenter = self.center;
        _isDragging = NO;
    }
    
    if (gesture.state == UIGestureRecognizerStateChanged) {
        CGFloat dx = translation.x;
        CGFloat dy = translation.y;
        if (!_isDragging && (fabs(dx) > 10 || fabs(dy) > 10)) {
            _isDragging = YES;
        }
        if (_isDragging) {
            self.center = CGPointMake(_lastCenter.x + dx, _lastCenter.y + dy);
        }
    }
    
    if (gesture.state == UIGestureRecognizerStateEnded) {
        if (_isDragging) {
            [self snapToEdge];
        }
    }
}

- (void)snapToEdge {
    UIView *superview = self.superview;
    if (!superview) return;
    
    CGRect bounds = superview.bounds;
    CGFloat margin = 10;
    CGFloat cx = self.center.x;
    CGFloat cy = self.center.y;
    
    if (cx < bounds.size.width / 2) {
        cx = 25 + margin;
    } else {
        cx = bounds.size.width - 25 - margin;
    }
    
    cy = MAX(25 + margin, MIN(cy, bounds.size.height - 25 - margin));
    
    [UIView animateWithDuration:0.3
                          delay:0
         usingSpringWithDamping:0.7
          initialSpringVelocity:0.5
                        options:0
                     animations:^{
        self.center = CGPointMake(cx, cy);
    } completion:nil];
}

- (void)updateStatus:(BOOL)enabled {
    _statusDot.backgroundColor = enabled ?
        [UIColor colorWithRed:0.0 green:1.0 blue:0.5 alpha:1.0] :
        [UIColor colorWithRed:1.0 green:0.3 blue:0.3 alpha:1.0];
    self.layer.borderColor = enabled ?
        [UIColor colorWithRed:0.0 green:0.9 blue:0.7 alpha:1.0].CGColor :
        [UIColor colorWithRed:1.0 green:0.3 blue:0.3 alpha:0.8].CGColor;
}

@end


// ─── Toggle Row ──────────────────────────────────────────────────────────────

@interface HideJBToggleRow : UIView
@property (nonatomic, strong) UILabel *titleLabel;
@property (nonatomic, strong) UILabel *descLabel;
@property (nonatomic, strong) UISwitch *toggle;
@property (nonatomic, copy) void (^onToggle)(BOOL);
@end

@implementation HideJBToggleRow

- (instancetype)initWithTitle:(NSString *)title description:(NSString *)desc isOn:(BOOL)isOn {
    self = [super initWithFrame:CGRectMake(0, 0, 280, 60)];
    if (self) {
        _titleLabel = [[UILabel alloc] init];
        _titleLabel.text = title;
        _titleLabel.font = [UIFont boldSystemFontOfSize:14];
        _titleLabel.textColor = [UIColor whiteColor];
        _titleLabel.translatesAutoresizingMaskIntoConstraints = NO;
        [self addSubview:_titleLabel];
        
        _descLabel = [[UILabel alloc] init];
        _descLabel.text = desc;
        _descLabel.font = [UIFont systemFontOfSize:11];
        _descLabel.textColor = [UIColor colorWithWhite:0.6 alpha:1.0];
        _descLabel.translatesAutoresizingMaskIntoConstraints = NO;
        [self addSubview:_descLabel];
        
        _toggle = [[UISwitch alloc] init];
        _toggle.on = isOn;
        _toggle.onTintColor = [UIColor colorWithRed:0.0 green:0.85 blue:0.65 alpha:1.0];
        _toggle.translatesAutoresizingMaskIntoConstraints = NO;
        [_toggle addTarget:self action:@selector(toggled:) forControlEvents:UIControlEventValueChanged];
        [self addSubview:_toggle];
        
        [NSLayoutConstraint activateConstraints:@[
            [_titleLabel.leadingAnchor constraintEqualToAnchor:self.leadingAnchor constant:16],
            [_titleLabel.topAnchor constraintEqualToAnchor:self.topAnchor constant:10],
            [_descLabel.leadingAnchor constraintEqualToAnchor:self.leadingAnchor constant:16],
            [_descLabel.topAnchor constraintEqualToAnchor:_titleLabel.bottomAnchor constant:2],
            [_toggle.trailingAnchor constraintEqualToAnchor:self.trailingAnchor constant:-16],
            [_toggle.centerYAnchor constraintEqualToAnchor:self.centerYAnchor],
        ]];
        
        UIView *separator = [[UIView alloc] init];
        separator.backgroundColor = [UIColor colorWithWhite:0.2 alpha:1.0];
        separator.translatesAutoresizingMaskIntoConstraints = NO;
        [self addSubview:separator];
        [NSLayoutConstraint activateConstraints:@[
            [separator.leadingAnchor constraintEqualToAnchor:self.leadingAnchor constant:16],
            [separator.trailingAnchor constraintEqualToAnchor:self.trailingAnchor constant:-16],
            [separator.bottomAnchor constraintEqualToAnchor:self.bottomAnchor],
            [separator.heightAnchor constraintEqualToConstant:0.5],
        ]];
    }
    return self;
}

- (void)toggled:(UISwitch *)sender {
    if (_onToggle) _onToggle(sender.isOn);
}

@end


// ─── Control Panel ───────────────────────────────────────────────────────────

@interface HideJBControlPanel : UIView
@property (nonatomic, assign) BOOL isExpanded;
@property (nonatomic, strong) UIScrollView *scrollView;
@property (nonatomic, strong) UIStackView *stackView;
@property (nonatomic, strong) HideJBToggleRow *masterToggle;
@property (nonatomic, strong) NSArray<HideJBToggleRow *> *toggleRows;
- (void)refreshToggles;
@end

@implementation HideJBControlPanel

- (instancetype)init {
    self = [super initWithFrame:CGRectMake(0, 0, 300, 700)];
    if (self) {
        self.backgroundColor = [UIColor colorWithRed:0.08 green:0.08 blue:0.12 alpha:0.97];
        self.layer.cornerRadius = 20;
        self.layer.borderWidth = 1;
        self.layer.borderColor = [UIColor colorWithRed:0.0 green:0.9 blue:0.7 alpha:0.4].CGColor;
        self.layer.shadowColor = [UIColor blackColor].CGColor;
        self.layer.shadowOffset = CGSizeMake(0, 10);
        self.layer.shadowRadius = 30;
        self.layer.shadowOpacity = 0.7;
        self.clipsToBounds = NO;
        self.alpha = 0;
        self.transform = CGAffineTransformMakeScale(0.8, 0.8);
        
        UILabel *header = [[UILabel alloc] initWithFrame:CGRectMake(0, 0, 300, 55)];
        header.text = @"  🛡️  HideJB Control";
        header.font = [UIFont boldSystemFontOfSize:18];
        header.textColor = [UIColor colorWithRed:0.0 green:0.9 blue:0.7 alpha:1.0];
        header.textAlignment = NSTextAlignmentLeft;
        header.backgroundColor = [UIColor colorWithRed:0.06 green:0.06 blue:0.09 alpha:1.0];
        UIBezierPath *headerMask = [UIBezierPath bezierPathWithRoundedRect:CGRectMake(0, 0, 300, 55)
                                                         byRoundingCorners:UIRectCornerTopLeft | UIRectCornerTopRight
                                                               cornerRadii:CGSizeMake(20, 20)];
        CAShapeLayer *headerShape = [CAShapeLayer layer];
        headerShape.path = headerMask.CGPath;
        header.layer.mask = headerShape;
        [self addSubview:header];
        
        _scrollView = [[UIScrollView alloc] initWithFrame:CGRectMake(0, 55, 300, 645)];
        _scrollView.showsVerticalScrollIndicator = YES;
        _scrollView.indicatorStyle = UIScrollViewIndicatorStyleWhite;
        [self addSubview:_scrollView];
        
        _stackView = [[UIStackView alloc] init];
        _stackView.axis = UILayoutConstraintAxisVertical;
        _stackView.spacing = 0;
        _stackView.translatesAutoresizingMaskIntoConstraints = NO;
        [_scrollView addSubview:_stackView];
        
        [NSLayoutConstraint activateConstraints:@[
            [_stackView.topAnchor constraintEqualToAnchor:_scrollView.topAnchor],
            [_stackView.leadingAnchor constraintEqualToAnchor:_scrollView.leadingAnchor],
            [_stackView.trailingAnchor constraintEqualToAnchor:_scrollView.trailingAnchor],
            [_stackView.bottomAnchor constraintEqualToAnchor:_scrollView.bottomAnchor],
            [_stackView.widthAnchor constraintEqualToConstant:300],
        ]];
        
        _masterToggle = [[HideJBToggleRow alloc] initWithTitle:@"🟢 Master Switch"
                                                    description:@"Enable/disable all bypasses"
                                                          isOn:HideJB_isEnabled()];
        _masterToggle.onToggle = ^(BOOL on) {
            HideJB_setEnabled(on);
        };
        [_stackView addArrangedSubview:_masterToggle];
        [_masterToggle.heightAnchor constraintEqualToConstant:60].active = YES;
        
        UIView *spacer = [[UIView alloc] init];
        spacer.backgroundColor = [UIColor colorWithRed:0.0 green:0.9 blue:0.7 alpha:0.1];
        [_stackView addArrangedSubview:spacer];
        [spacer.heightAnchor constraintEqualToConstant:8].active = YES;
        
        NSArray *toggleDefs = @[
            @[@"📂 File System", @"170+ paths, stat/fopen/NSFileManager", @(HideJB_fileChecksOn())],
            @[@"🌐 URL Schemes", @"cydia/sileo/zbra/flex/trollstore/ts", @(HideJB_urlSchemesOn())],
            @[@"📦 Dyld Images", @"Hide JB dylibs + header + vmaddr", @(HideJB_dyldOn())],
            @[@"🔒 Sandbox+Root", @"fork/system/popen + uid/gid spoof", @(HideJB_sandboxOn())],
            @[@"⚙️ Anti-Debug", @"sysctl P_TRACED + ptrace + proclist", @(HideJB_sysctlOn())],
            @[@"🔑 Env Vars", @"DYLD_INSERT_LIBRARIES + environ", @(HideJB_envVarsOn())],
            @[@"🔗 Dlopen/ObjC", @"dlopen/dladdr/objc_getClass", @(HideJB_dlopenOn())],
            @[@"↗️ Symlinks", @"readlink/realpath JB detection", @(HideJB_symlinksOn())],
            @[@"💾 RootFS", @"statfs MNT_RDONLY + write tests", @(HideJB_rootFSOn())],
            @[@"🧬 ObjC Runtime", @"Block JB class lookups", @(HideJB_objcRuntimeOn())],
            @[@"🌍 Network/Ports", @"Block SSH/Frida/Cycript ports", @(HideJB_networkOn())],
            @[@"⚡ Mach Kernel", @"IOSurface/exception ports/task", @(HideJB_machKernelOn())],
            @[@"🛰️ Server-Side", @"HTTP body+headers + RoC-J + device", @(HideJB_serverSideOn())],
            @[@"🛑 Anti-Term", @"Block exit/abort/kill/terminate", @(HideJB_antiTermOn())],
            @[@"🐵 JB Libraries", @"JailMonkey/Checker/DTT/IOSSec", @(HideJB_jbLibsOn())],
        ];
        
        void (^setters[])(BOOL) = {
            ^(BOOL on) { HideJB_setFileChecks(on); },
            ^(BOOL on) { HideJB_setURLSchemes(on); },
            ^(BOOL on) { HideJB_setDyld(on); },
            ^(BOOL on) { HideJB_setSandbox(on); },
            ^(BOOL on) { HideJB_setSysctl(on); },
            ^(BOOL on) { HideJB_setEnvVars(on); },
            ^(BOOL on) { HideJB_setDlopen(on); },
            ^(BOOL on) { HideJB_setSymlinks(on); },
            ^(BOOL on) { HideJB_setRootFS(on); },
            ^(BOOL on) { HideJB_setObjCRuntime(on); },
            ^(BOOL on) { HideJB_setNetwork(on); },
            ^(BOOL on) { HideJB_setMachKernel(on); },
            ^(BOOL on) { HideJB_setServerSide(on); },
            ^(BOOL on) { HideJB_setAntiTerm(on); },
            ^(BOOL on) { HideJB_setJBLibs(on); },
        };
        
        NSMutableArray *rows = [NSMutableArray array];
        for (NSUInteger i = 0; i < toggleDefs.count; i++) {
            NSArray *def = toggleDefs[i];
            HideJBToggleRow *row = [[HideJBToggleRow alloc] initWithTitle:def[0]
                                                              description:def[1]
                                                                    isOn:[def[2] boolValue]];
            row.onToggle = setters[i];
            [_stackView addArrangedSubview:row];
            [row.heightAnchor constraintEqualToConstant:60].active = YES;
            [rows addObject:row];
        }
        _toggleRows = [rows copy];
        
        UIView *footer = [[UIView alloc] init];
        footer.backgroundColor = [UIColor clearColor];
        [_stackView addArrangedSubview:footer];
        [footer.heightAnchor constraintEqualToConstant:20].active = YES;
    }
    return self;
}

- (void)showAnimated {
    _isExpanded = YES;
    [UIView animateWithDuration:0.35
                          delay:0
         usingSpringWithDamping:0.8
          initialSpringVelocity:0.5
                        options:0
                     animations:^{
        self.alpha = 1;
        self.transform = CGAffineTransformIdentity;
    } completion:nil];
}

- (void)hideAnimated {
    _isExpanded = NO;
    [UIView animateWithDuration:0.25 animations:^{
        self.alpha = 0;
        self.transform = CGAffineTransformMakeScale(0.8, 0.8);
    }];
}

- (void)refreshToggles {
    _masterToggle.toggle.on = HideJB_isEnabled();
    BOOL (*getters[])(void) = {
        HideJB_fileChecksOn,
        HideJB_urlSchemesOn,
        HideJB_dyldOn,
        HideJB_sandboxOn,
        HideJB_sysctlOn,
        HideJB_envVarsOn,
        HideJB_dlopenOn,
        HideJB_symlinksOn,
        HideJB_rootFSOn,
        HideJB_objcRuntimeOn,
        HideJB_networkOn,
        HideJB_machKernelOn,
        HideJB_serverSideOn,
        HideJB_antiTermOn,
        HideJB_jbLibsOn,
    };
    for (NSUInteger i = 0; i < _toggleRows.count; i++) {
        _toggleRows[i].toggle.on = getters[i]();
    }
}

@end


// ─── Window Manager ──────────────────────────────────────────────────────────

static UIWindow *panelWindow = nil;
static HideJBFloatingButton *floatingButton = nil;
static HideJBControlPanel *controlPanel = nil;
static id tapTarget = nil;

void HideJB_showPanel() {
    if (panelWindow) return;
    
    UIWindowScene *scene = nil;
    for (UIScene *s in [UIApplication sharedApplication].connectedScenes) {
        if ([s isKindOfClass:[UIWindowScene class]] && s.activationState == UISceneActivationStateForegroundActive) {
            scene = (UIWindowScene *)s;
            break;
        }
    }
    if (!scene) {
        for (UIScene *s in [UIApplication sharedApplication].connectedScenes) {
            if ([s isKindOfClass:[UIWindowScene class]]) {
                scene = (UIWindowScene *)s;
                break;
            }
        }
    }
    if (!scene) return;
    
    panelWindow = [[UIWindow alloc] initWithWindowScene:scene];
    panelWindow.frame = scene.coordinateSpace.bounds;
    panelWindow.windowLevel = UIWindowLevelAlert + 100;
    panelWindow.backgroundColor = [UIColor clearColor];
    panelWindow.userInteractionEnabled = YES;
    panelWindow.rootViewController = [[UIViewController alloc] init];
    panelWindow.rootViewController.view.backgroundColor = [UIColor clearColor];
    
    UIView *container = panelWindow.rootViewController.view;
    
    floatingButton = [[HideJBFloatingButton alloc] init];
    floatingButton.center = CGPointMake(container.bounds.size.width - 40, container.bounds.size.height * 0.3);
    [container addSubview:floatingButton];
    
    controlPanel = [[HideJBControlPanel alloc] init];
    controlPanel.center = CGPointMake(container.bounds.size.width / 2, container.bounds.size.height / 2);
    [container addSubview:controlPanel];
    
    tapTarget = [NSBlockOperation blockOperationWithBlock:^{
        if (floatingButton.isDragging) {
            floatingButton.isDragging = NO;
            return;
        }
        if (controlPanel.isExpanded) {
            [controlPanel hideAnimated];
        } else {
            [controlPanel refreshToggles];
            [controlPanel showAnimated];
        }
        [floatingButton updateStatus:HideJB_isEnabled()];
    }];
    UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:tapTarget action:@selector(main)];
    tap.numberOfTapsRequired = 1;
    [floatingButton addGestureRecognizer:tap];
    
    panelWindow.hidden = NO;
    
    // Pass through touches outside button and panel
    panelWindow.rootViewController.view.userInteractionEnabled = YES;
}

// ─── Hit Testing — pass through touches outside our UI ───────────────────────

%hook UIWindow

- (UIView *)hitTest:(CGPoint)point withEvent:(UIEvent *)event {
    if (self == panelWindow) {
        UIView *hit = %orig;
        if (hit == self || hit == self.rootViewController.view) {
            return nil;
        }
        return hit;
    }
    return %orig;
}

%end
