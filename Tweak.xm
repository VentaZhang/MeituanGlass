// MeituanGlass — 强制开启美团官方液态玻璃底栏 + 手搓自绘保底
// 设置：NSUserDefaults MeituanGlass.mode  0=关 1=官方玻璃 2=手搓自绘（默认1）
#import <UIKit/UIKit.h>
#import <objc/runtime.h>

static NSInteger MGMode(void) {
    NSNumber *n = [[NSUserDefaults standardUserDefaults] objectForKey:@"MeituanGlass.mode"];
    return n ? n.integerValue : 1;
}

// 官方玻璃：hook 所有 liquidGlass 相关 BOOL/NSNumber 判断，强制开
%hook NSObject
- (BOOL)liquidGlassTabBarMode {
    if (MGMode() == 1) return YES;
    return %orig;
}
- (BOOL)liquidGlass {
    if (MGMode() == 1) return YES;
    return %orig;
}
%end

// AB 配置读取兜底：类名/方法名未知时，用 KVC 拦截 liquidGlassTabBarEnabled
%hook MTGroupTabbarController
- (id)valueForKey:(NSString *)key {
    id v = %orig;
    if (MGMode() == 1 && [key isEqualToString:@"liquidGlassTabBarEnabled"]) return @YES;
    return v;
}
%end

// 手搓自绘保底：给系统 tabBar 加玻璃胶囊背景
%hook UITabBar
- (void)layoutSubviews {
    %orig;
    if (MGMode() != 2) return;
    if ([self viewWithTag:987654]) return;
    UIVisualEffectView *glass = nil;
    if (@available(iOS 26.0, *)) {
        glass = [[UIVisualEffectView alloc] initWithEffect:[UIGlassEffect effectWithStyle:UIGlassEffectStyleRegular]];
    } else {
        glass = [[UIVisualEffectView alloc] initWithEffect:[UIBlurEffect effectWithStyle:UIBlurEffectStyleSystemUltraThinMaterial]];
    }
    glass.tag = 987654;
    glass.frame = CGRectInset(self.bounds, 12, 4);
    glass.layer.cornerRadius = glass.frame.size.height / 2;
    glass.clipsToBounds = YES;
    glass.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    [self insertSubview:glass atIndex:0];
    self.backgroundImage = [UIImage new];
    self.shadowImage = [UIImage new];
    self.translucent = YES;
}
%end

%ctor {
    NSLog(@"[MeituanGlass] loaded mode=%ld", (long)MGMode());
}
