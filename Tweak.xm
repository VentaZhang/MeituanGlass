// MeituanGlass v2 — 手搓自绘玻璃底栏默认开 + 官方 hook 尝试
#import <UIKit/UIKit.h>
#import <objc/runtime.h>

static UIView *MGGlass = nil;

static void MGApplyGlass(UIView *bar) {
    if (!bar || MGGlass.superview == bar) return;
    [MGGlass removeFromSuperview];
    UIVisualEffectView *glass = nil;
    if (@available(iOS 26.0, *)) {
        glass = [[UIVisualEffectView alloc] initWithEffect:[UIGlassEffect effectWithStyle:UIGlassEffectStyleRegular]];
    } else {
        glass = [[UIVisualEffectView alloc] initWithEffect:[UIBlurEffect effectWithStyle:UIBlurEffectStyleSystemUltraThinMaterial]];
    }
    glass.frame = CGRectInset(bar.bounds, 12, 4);
    glass.layer.cornerRadius = glass.frame.size.height / 2;
    glass.clipsToBounds = YES;
    glass.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    glass.userInteractionEnabled = NO;
    [bar insertSubview:glass atIndex:0];
    MGGlass = glass;
    // 清掉原背景
    for (UIView *sub in bar.subviews) {
        if (sub != glass && sub.frame.size.height >= bar.bounds.size.height - 2 && sub.frame.size.width >= bar.bounds.size.width - 2) {
            sub.backgroundColor = [UIColor clearColor];
            sub.alpha = 0;
        }
    }
    bar.backgroundColor = [UIColor clearColor];
}

%hook UITabBar
- (void)layoutSubviews {
    %orig;
    MGApplyGlass(self);
}
%end

// 美团自定义底栏：PFBGroupTabBarView 等，名字含 TabBar 的宽底栏 view
%hook UIView
- (void)didMoveToWindow {
    %orig;
    if (!self.window) return;
    NSString *name = NSStringFromClass([self class]);
    if ([name containsString:@"TabBar"] && ![name containsString:@"Item"] && ![name containsString:@"Badge"]) {
        dispatch_async(dispatch_get_main_queue(), ^{
            if (self.bounds.size.width > 300 && self.bounds.size.height > 40 && self.bounds.size.height < 120) {
                MGApplyGlass(self);
            }
        });
    }
}
%end

%ctor {
    NSLog(@"[MeituanGlass] v2 loaded");
}
