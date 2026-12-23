#import <Cocoa/Cocoa.h>
@interface HUD:NSObject
-(void)show:(double)value;
-(void)showScreen:(NSScreen *)screen value:(double)value night:(BOOL)night;
@end
@implementation HUD {
 NSPanel *panel;
 NSImageView *icon;
 NSTextField *amount;
 NSView *bar;
 int generation;
}
-(void)preparePanel{
 if(!panel){
 panel=[[NSPanel alloc]initWithContentRect:NSMakeRect(0,0,246,54) styleMask:NSWindowStyleMaskBorderless|NSWindowStyleMaskNonactivatingPanel backing:NSBackingStoreBuffered defer:NO];
 panel.releasedWhenClosed=NO;
 panel.opaque=NO;panel.backgroundColor=NSColor.clearColor;panel.ignoresMouseEvents=YES;
 panel.hasShadow=YES;panel.hidesOnDeactivate=NO;panel.level=NSStatusWindowLevel;
 panel.collectionBehavior=NSWindowCollectionBehaviorCanJoinAllSpaces|NSWindowCollectionBehaviorFullScreenAuxiliary|NSWindowCollectionBehaviorTransient|NSWindowCollectionBehaviorIgnoresCycle;
 NSVisualEffectView *glass=[[NSVisualEffectView alloc]initWithFrame:panel.contentView.bounds];
 glass.material=NSVisualEffectMaterialHUDWindow;glass.state=NSVisualEffectStateActive;
 glass.appearance=[NSAppearance appearanceNamed:NSAppearanceNameDarkAqua];
 glass.wantsLayer=YES;glass.layer.cornerRadius=27;glass.layer.masksToBounds=YES;
 glass.layer.borderWidth=0.6;glass.layer.borderColor=[NSColor colorWithWhite:1 alpha:.24].CGColor;
 panel.contentView=glass;
 icon=[[NSImageView alloc]initWithFrame:NSMakeRect(16,14,26,26)];
 icon.contentTintColor=NSColor.whiteColor;icon.imageScaling=NSImageScaleProportionallyUpOrDown;
 [glass addSubview:icon];
 NSView *track=[[NSView alloc]initWithFrame:NSMakeRect(53,24,132,6)];
 track.wantsLayer=YES;track.layer.backgroundColor=[NSColor colorWithWhite:1 alpha:.24].CGColor;
 track.layer.cornerRadius=3;track.layer.masksToBounds=YES;[glass addSubview:track];
 bar=[[NSView alloc]initWithFrame:track.bounds];bar.wantsLayer=YES;bar.layer.backgroundColor=NSColor.whiteColor.CGColor;bar.layer.cornerRadius=3;[track addSubview:bar];
 amount=[NSTextField labelWithString:@""];amount.frame=NSMakeRect(189,18,43,18);
 amount.font=[NSFont monospacedDigitSystemFontOfSize:12 weight:NSFontWeightMedium];
 amount.alignment=NSTextAlignmentRight;amount.textColor=NSColor.whiteColor;[glass addSubview:amount];
 }
}
-(void)show:(double)value{
 NSScreen *screen=NSScreen.mainScreen;
 for(NSScreen *s in NSScreen.screens)if(NSPointInRect(NSEvent.mouseLocation,s.frame))screen=s;
 [self present:value screen:screen symbol:value>0?@"light.max":@"light.min" name:@"键盘背光"];
}
-(void)showScreen:(NSScreen *)screen value:(double)value night:(BOOL)night {
 [self present:value screen:screen symbol:night?@"moon.fill":@"sun.max.fill" name:night?@"夜间调暗":@"屏幕亮度"];
}
-(void)present:(double)value screen:(NSScreen *)screen symbol:(NSString *)symbol name:(NSString *)name {
 if(!screen)return;
 [NSObject cancelPreviousPerformRequestsWithTarget:self selector:@selector(discardHUD) object:nil];
 [self preparePanel];
 ++generation;
 NSRect f=screen.visibleFrame;
 [panel setFrameOrigin:NSMakePoint(round(NSMidX(f)-123),NSMaxY(f)-76)];
 icon.image=[NSImage imageWithSystemSymbolName:symbol accessibilityDescription:name]?:[NSImage imageWithSystemSymbolName:@"keyboard" accessibilityDescription:name];
 bar.frame=NSMakeRect(0,0,132*fmax(0,value),6);
 amount.stringValue=value<0?@"不可用":[NSString stringWithFormat:@"%.0f%%",value*100];
 [panel.contentView.layer removeAllAnimations];panel.alphaValue=1;[panel orderFrontRegardless];
 [NSObject cancelPreviousPerformRequestsWithTarget:self selector:@selector(fade) object:nil];
 [self performSelector:@selector(fade) withObject:nil afterDelay:0.95];
}
-(void)fade{
 int ticket=generation;
 [NSAnimationContext runAnimationGroup:^(NSAnimationContext *c){
 c.duration=NSWorkspace.sharedWorkspace.accessibilityDisplayShouldReduceMotion?0:0.16;
 self->panel.animator.alphaValue=0;
 } completionHandler:^{
    if(ticket!=self->generation)return;
    [self->panel orderOut:nil];
    // Reuse during a burst of key presses, then free the hidden HUD and its layers.
    [self performSelector:@selector(discardHUD) withObject:nil afterDelay:2];
 }];
}
-(void)discardHUD {
 if(panel.visible)return;
 [panel close];panel=nil;icon=nil;amount=nil;bar=nil;
}
@end
