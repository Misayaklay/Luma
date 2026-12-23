#import <Cocoa/Cocoa.h>
#import <ApplicationServices/ApplicationServices.h>
#include <assert.h>
#define AXIsProcessTrusted() false
#define main testApplication
#import "../main.m"
#undef main
#undef AXIsProcessTrusted
@interface FakeKeyboard:NSObject
@property float level;
@end
@implementation FakeKeyboard
- (float)brightnessForKeyboard:(uint64_t)k {assert(k==77);return _level;}
- (BOOL)setBrightness:(float)b forKeyboard:(uint64_t)k {assert(k==77);_level=b;return YES;}
@end
int main(void) {@autoreleasepool {
    [LumaApplication sharedApplication];
    [NSApp setActivationPolicy:NSApplicationActivationPolicyAccessory];
    [NSApp finishLaunching];
    NSString *suite=[@"Luma.test." stringByAppendingString:NSUUID.UUID.UUIDString];
    prefs=[[NSUserDefaults alloc]initWithSuiteName:suite];
    bindings=defaultsKeys();
    FakeKeyboard *kb=[FakeKeyboard new];kb.level=.375;
    client=(KB *)kb;device=@77;
    app=[Luma new];
    [app makeWindow];
    assert(![app respondsToSelector:NSSelectorFromString(@"ensureScreens")]);
    NSStatusItem *item=[app valueForKey:@"statusItem"];
    assert(item.button && item.visible);
    [app toggleMenu:item.button];
    NSSlider *slider=[app valueForKey:@"menuSlider"];
    assert(slider.enabled && slider.doubleValue==.375);
    [app toggleLight:nil];assert(kb.level==0 && slider.doubleValue==0);
    [app toggleLight:nil];assert(kb.level==.375);
    slider.doubleValue=.5;[app slideKeyboard:slider];assert(kb.level==.5);
    adjust(Up,YES);assert(slider.doubleValue==.5+1./64);
    [app keyboardChanged:-1];assert(!slider.enabled);
    [app done];[app removeMenuItem];
    [prefs removePersistentDomainForName:suite];
    puts("PASS Luma AppKit keyboard menu, slider, off, restore, fine step and no screen controller");
}}
