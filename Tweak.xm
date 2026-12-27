#import <UIKit/UIKit.h>
static void MGApply(UIView *bar){
 if(!bar||bar.bounds.size.width<300) return;
 for(UIView *v in [bar subviews]) if([v.accessibilityIdentifier isEqualToString:@"MGGlass"]) return;
 UIView *glass;
 if(@available(iOS 26.0,*)){ Class c=NSClassFromString(@"UIGlassEffect"); UIVisualEffectView *e=[[UIVisualEffectView alloc]initWithEffect:[[c alloc]init]]; glass=e; }
 else glass=[[UIVisualEffectView alloc]initWithEffect:[UIBlurEffect effectWithStyle:UIBlurEffectStyleSystemUltraThinMaterial]];
 glass.accessibilityIdentifier=@"MGGlass"; glass.userInteractionEnabled=NO;
 glass.frame=CGRectInset(bar.bounds,12,4); glass.layer.cornerRadius=glass.frame.size.height/2; glass.clipsToBounds=YES;
 glass.autoresizingMask=UIViewAutoresizingFlexibleWidth|UIViewAutoresizingFlexibleHeight;
 [bar insertSubview:glass atIndex:0];
 // clear only large background views, keep icons (small views)
 for(UIView *v in bar.subviews){ if(v==glass) continue; if(v.frame.size.width>bar.bounds.size.width*0.9 && v.frame.size.height>bar.bounds.size.height*0.8){ v.backgroundColor=[UIColor clearColor]; v.alpha=0; } }
 bar.backgroundColor=[UIColor clearColor];
}
%hook UITabBar
- (void)layoutSubviews{ %orig; MGApply(self); }
%end
%hook UIView
- (void)didMoveToWindow{ %orig; NSString *n=NSStringFromClass([self class]); if([n containsString:@"TabBar"]&&![n containsString:@"Item"]&&![n containsString:@"Badge"]) dispatch_async(dispatch_get_main_queue(),^{ MGApply(self); }); }
%end
%ctor{ NSLog(@"MeituanGlass v3"); }
