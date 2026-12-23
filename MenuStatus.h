#pragma once
#import <Cocoa/Cocoa.h>

static NSString *const LumaStatusIdentifier=@"cn.misayaklay.Luma.brightness";

// Some AppKit sessions return no AXExtrasMenuBar even with a live, attached
// status button. Expose that same button (including its native press action)
// only when the system has not supplied an accessibility container.
@interface LumaApplication : NSApplication
@property(nonatomic,weak) NSStatusItem *brightnessItem;
@end
@implementation LumaApplication {
    NSAccessibilityElement *extras;
}
- (void)setBrightnessItem:(NSStatusItem *)item {
    if(_brightnessItem==item)return;
    extras=nil;
    _brightnessItem=item;
}
- (id)accessibilityExtrasMenuBar {
    id native=[super accessibilityExtrasMenuBar];
    if(native)return native;
    NSStatusItem *item=self.brightnessItem;
    NSStatusBarButton *button=item.button;
    if(!item.visible || !button.window || !item.statusBar)return nil;
    if(!extras){
        extras=[NSAccessibilityElement accessibilityElementWithRole:NSAccessibilityMenuBarRole
                frame:button.accessibilityFrame label:@"Luma" parent:self];
        extras.accessibilityChildren=@[button];
    }
    extras.accessibilityFrame=button.accessibilityFrame;
    return extras;
}
@end
