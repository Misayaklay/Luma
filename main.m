#define LUMA_KEYS_ONLY 1
#import "Keys.h"
#import "HUD.h"
#import "MenuIcon.h"
#import "MenuStatus.h"
#import <ServiceManagement/ServiceManagement.h>
#import <Carbon/Carbon.h>
static const BOOL keyboardEnabled=YES;
static CFMachPortRef tap;
static BOOL held[258];
static NSUserDefaults *prefs;
static NSArray *bindings;
static NSInteger recording=-1;
static HUD *hud;
#import "KeyboardLight.h"
@interface Luma:NSObject<NSApplicationDelegate,NSWindowDelegate,NSPopoverDelegate>
-(void)keyboardChanged:(double)value;
-(void)capture:(int)key flags:(NSUInteger)m;
-(void)openSettings;
-(void)refresh;
@end
static Luma *app;
static void adjust(int action,BOOL fine){
#ifdef MISAYA
 if(!keyboardEnabled)return;
#endif
 double value=stepKeyboard(action,fine);
 [hud show:value];
 [app keyboardChanged:value];
}

#import "Hotkeys.h"
static char statusVisibleContext;
@implementation Luma {
 id flagMonitor;
 NSWindow *window;
 NSImageView *logo;
 NSSlider *keyboardLevelSlider,*menuSlider;
 NSTextField *keyboardPercent,*menuPercent;
 NSButton *buttons[3],*access,*login,*activeRecorder,*showItem,*menuToggle;
 NSTextField *status,*tip;
 NSStatusItem *statusItem;
 BOOL rebuildMenuItem;
 NSPopover *pop;
}
-(void)startBacklight {
 prefs=NSUserDefaults.standardUserDefaults;
 bindings=[prefs arrayForKey:@"keys"];
 if(bindings.count!=3)bindings=defaultsKeys();
 hud=[HUD new];
 [self watchMenuBar];[self syncMenuBar];[self menuEnvironmentChanged:nil];
 [self watchEditor];
 installTap();
}
-(void)watchEditor{
 if(flagMonitor)return;
 [NSDistributedNotificationCenter.defaultCenter addObserver:self selector:@selector(theme:) name:@"AppleInterfaceThemeChangedNotification" object:nil];
 flagMonitor=[NSEvent addLocalMonitorForEventsMatchingMask:NSEventMaskFlagsChanged handler:^NSEvent *(NSEvent *e){
 if(recording>=0){NSString *s=mods(e.modifierFlags);self->activeRecorder.title=s.length?s:@"请按组合键";}
 return e;
 }];
}
-(void)watchMenuBar {
 NSNotificationCenter *workspace=NSWorkspace.sharedWorkspace.notificationCenter;
 for(NSNotificationName name in @[NSWorkspaceDidWakeNotification,NSWorkspaceScreensDidWakeNotification,
                                  NSWorkspaceSessionDidBecomeActiveNotification,NSWorkspaceDidLaunchApplicationNotification])
    [workspace addObserver:self selector:@selector(menuEnvironmentChanged:) name:name object:nil];
 [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(menuEnvironmentChanged:)
    name:NSApplicationDidChangeScreenParametersNotification object:nil];
}
-(void)menuEnvironmentChanged:(NSNotification *)note {
 if([prefs boolForKey:@"hideMenuBar"])return;
 if([note.name isEqual:NSWorkspaceDidLaunchApplicationNotification]){
    NSRunningApplication *host=note.userInfo[NSWorkspaceApplicationKey];
    NSString *bundle=host.bundleIdentifier;
    if(![bundle isEqual:@"com.apple.controlcenter"] && ![bundle isEqual:@"com.apple.systemuiserver"])return;
    rebuildMenuItem=YES;
 }
 [NSObject cancelPreviousPerformRequestsWithTarget:self selector:@selector(checkMenuBar) object:nil];
 [self performSelector:@selector(checkMenuBar) withObject:nil afterDelay:.45];
}
-(void)checkMenuBar {
 if([prefs boolForKey:@"hideMenuBar"])return;
 // A hidden menu bar or a crowded notch is not a detached status item.
 // Never infer failure from window visibility, coordinates, or an AX query.
 if(rebuildMenuItem || !statusItem.statusBar || !statusItem.button.window){
    if(pop.shown){rebuildMenuItem=YES;return;}
    [self removeMenuItem];
 }
 [self syncMenuBar];
}
-(void)removeMenuItem {
 [NSObject cancelPreviousPerformRequestsWithTarget:self selector:@selector(checkMenuBar) object:nil];
 rebuildMenuItem=NO;
 if(!statusItem)return;
 [(LumaApplication *)NSApp setBrightnessItem:nil];
 [statusItem removeObserver:self forKeyPath:@"visible" context:&statusVisibleContext];
 [NSStatusBar.systemStatusBar removeStatusItem:statusItem];
 statusItem=nil;
}
-(void)observeValueForKeyPath:(NSString *)key ofObject:(id)object change:(NSDictionary *)change context:(void *)context {
 if(context!=&statusVisibleContext){[super observeValueForKeyPath:key ofObject:object change:change context:context];return;}
 if(object==statusItem && !statusItem.visible)[self menuEnvironmentChanged:nil];
}
-(void)syncMenuBar{
 BOOL visible=![prefs boolForKey:@"hideMenuBar"];
 showItem.state=visible?NSControlStateValueOn:NSControlStateValueOff;
 if(!visible){
    [self removeMenuItem];
    [pop close];return;
 }
 if(!statusItem){
    statusItem=[NSStatusBar.systemStatusBar statusItemWithLength:NSSquareStatusItemLength];
    statusItem.autosaveName=LumaStatusIdentifier;
    [statusItem addObserver:self forKeyPath:@"visible" options:0 context:&statusVisibleContext];
    [(LumaApplication *)NSApp setBrightnessItem:statusItem];
 }
 if(!statusItem.visible)statusItem.visible=YES;
 NSStatusBarButton *b=statusItem.button;
 if(!b.image)b.image=lumaMenuIcon();
 b.enabled=YES;
 b.accessibilityElement=YES;
 b.accessibilityRole=NSAccessibilityMenuBarItemRole;
 b.accessibilityIdentifier=LumaStatusIdentifier;
 b.accessibilityLabel=@"Luma 键盘背光";
 b.toolTip=@"Luma · 点击调节键盘背光，右键打开设置";
 b.target=self;b.action=@selector(toggleMenu:);
 [b sendActionOn:NSEventMaskLeftMouseUp|NSEventMaskRightMouseUp];
}
-(void)changeMenuBar:(NSButton *)sender{
 [prefs setBool:sender.state!=NSControlStateValueOn forKey:@"hideMenuBar"];
 [self syncMenuBar];
 if(statusItem)[self menuEnvironmentChanged:nil];
}
-(void)toggleMenu:(NSStatusBarButton *)sender{
 NSEvent *e=NSApp.currentEvent;
 if(e.type==NSEventTypeRightMouseUp || (e.type==NSEventTypeLeftMouseUp && (e.modifierFlags&ctrl))){
    [self openSettings];return;
 }
 if(pop.shown){[pop close];return;}
 if(!pop){
    NSViewController *page=[NSViewController new];
    NSView *view=[[NSView alloc] initWithFrame:NSMakeRect(0,0,282,112)];
    page.view=view;
    text(view,@"键盘背光",18,78,125,14,YES);
    menuPercent=text(view,@"",179,77,82,13,NO);
    menuPercent.alignment=NSTextAlignmentRight;
    menuSlider=[NSSlider sliderWithValue:0 minValue:0 maxValue:1 target:self action:@selector(slideKeyboard:)];
    menuSlider.frame=NSMakeRect(16,46,250,24);menuSlider.continuous=YES;
    menuSlider.accessibilityLabel=@"键盘背光亮度";[view addSubview:menuSlider];
    menuToggle=button(view,@"关闭背光",11,7,112,@selector(toggleLight:));
    button(view,@"设置…",182,7,88,@selector(openSettings));
    pop=[NSPopover new];pop.behavior=NSPopoverBehaviorTransient;pop.contentViewController=page;pop.delegate=self;
 }
 [self keyboardChanged:keyboardLevel()];
 [pop showRelativeToRect:sender.bounds ofView:sender preferredEdge:NSRectEdgeMinY];
}
-(void)popoverDidClose:(NSNotification *)n{
 pop=nil;menuSlider=nil;menuToggle=nil;menuPercent=nil;
 if(rebuildMenuItem)[self menuEnvironmentChanged:nil];
}
-(void)keyboardChanged:(double)value{
 menuSlider.enabled=menuToggle.enabled=keyboardLevelSlider.enabled=value>=0;
 menuSlider.doubleValue=keyboardLevelSlider.doubleValue=MAX(0,value);
 menuToggle.title=value>0?@"关闭背光":@"恢复背光";
 NSString *level=value>=0?[NSString stringWithFormat:@"%.0f%%",value*100]:@"不可用";
 menuPercent.stringValue=level;keyboardPercent.stringValue=level;
}
-(void)slideKeyboard:(NSSlider *)slider{
 [self keyboardChanged:setKeyboardLevel(keyboardLevel(),slider.doubleValue)];
}
-(void)toggleLight:(id)sender{[self keyboardChanged:stepKeyboard(Toggle,NO)];}
-(void)applicationWillTerminate:(NSNotification *)n{
 [self removeMenuItem];
 if(flagMonitor)[NSEvent removeMonitor:flagMonitor];
 if(tap){CFMachPortInvalidate(tap);CFRelease(tap);tap=NULL;}
}
-(void)applicationDidFinishLaunching:(NSNotification *)n{
 [self startBacklight];
 if(![NSProcessInfo.processInfo.arguments containsObject:@"--background"]){
 NSAppleEventDescriptor *ev=NSAppleEventManager.sharedAppleEventManager.currentAppleEvent;
 if([ev paramDescriptorForKeyword:keyAEPropData].enumCodeValue!=keyAELaunchedAsLogInItem)[self openSettings];
 }
}
-(void)theme:(NSNotification *)n{
 dispatch_async(dispatch_get_main_queue(),^{[self appearance];});
}
-(void)appearance{
 if(!window)return;
 BOOL dark=[[NSApp.effectiveAppearance bestMatchFromAppearancesWithNames:@[NSAppearanceNameAqua,NSAppearanceNameDarkAqua]] isEqual:NSAppearanceNameDarkAqua];
 // The settings logo is only 56 pt. Keep a single small rendition, not
 // every layer of the Finder artwork on the application object.
 NSURL *file=[NSBundle.mainBundle URLForResource:dark?@"LumaDark":@"Luma" withExtension:@"icns"];
 if(!file)return;
 CGImageSourceRef source=CGImageSourceCreateWithURL((__bridge CFURLRef)file,NULL);
 if(!source)return;
 size_t best=0,width=SIZE_MAX;
 for(size_t i=0;i<CGImageSourceGetCount(source);i++){
    NSDictionary *props=CFBridgingRelease(CGImageSourceCopyPropertiesAtIndex(source,i,NULL));
    size_t pixels=[props[(__bridge NSString *)kCGImagePropertyPixelWidth] unsignedIntegerValue];
    if(pixels>=112 && pixels<width){width=pixels;best=i;}
 }
 CGImageRef image=CGImageSourceCreateImageAtIndex(source,best,NULL);
 if(image){
    logo.image=[[NSImage alloc]initWithCGImage:image size:NSMakeSize(56,56)];
    CGImageRelease(image);
 }
 CFRelease(source);
}
-(BOOL)applicationShouldHandleReopen:(NSApplication *)sender hasVisibleWindows:(BOOL)visible{[self openSettings];return NO;}
-(void)applicationDidBecomeActive:(NSNotification *)n{[self menuEnvironmentChanged:nil];if(window){recording=-1;[self refresh];}}
-(void)windowDidResignKey:(NSNotification *)n{
 if(n.object!=window)return;
 recording=-1;[self refresh];}
-(void)makeWindow {

 window=[[NSWindow alloc]initWithContentRect:NSMakeRect(0,0,436,512)
         styleMask:NSWindowStyleMaskTitled|NSWindowStyleMaskClosable backing:NSBackingStoreBuffered defer:NO];
 window.title=@"Luma";
 window.titleVisibility=NSWindowTitleHidden;
 window.titlebarAppearsTransparent=YES;
 window.releasedWhenClosed=NO;
 window.delegate=self;
 NSView *v=window.contentView;
 logo=[[NSImageView alloc]initWithFrame:NSMakeRect(18,448,56,56)];
 [v addSubview:logo];
 [self appearance];
 text(v,@"Luma",82,475,176,19,YES);
 status=text(v,@"",82,454,224,12,NO);
 access=button(v,@"前往授权",310,460,104,@selector(authorize));
    keyboardLevelSlider=[NSSlider sliderWithValue:0 minValue:0 maxValue:1 target:self action:@selector(slideKeyboard:)];
    keyboardLevelSlider.frame=NSMakeRect(26,405,248,26);
    keyboardLevelSlider.accessibilityLabel=@"键盘背光亮度";
    [v addSubview:keyboardLevelSlider];
    keyboardPercent=text(v,@"",278,407,58,13,NO);
    button(v,@"开关",340,402,76,@selector(toggleLight:));
    [self keyboardChanged:keyboardLevel()];
 NSView *keyboardPanel=[[NSView alloc]initWithFrame:NSMakeRect(24,159,388,231)];
 [v addSubview:keyboardPanel];
 NSArray *titles=@[@"降低背光",@"提高背光",@"关闭或恢复背光"];
 for(int i=0;i<3;i++){
    int y=184-i*54;
    text(keyboardPanel,titles[i],5,y+5,162,14,YES);
    buttons[i]=button(keyboardPanel,@"",193,y,194,@selector(record:));
    buttons[i].tag=i;
    buttons[i].accessibilityLabel=titles[i];
 }
 text(keyboardPanel,@"调节时加按 ⇧ 微调。开启时恢复上次背光亮度。",5,26,376,12,NO);
 tip=text(v,@"",28,131,383,12,NO);
 login=[NSButton checkboxWithTitle:@"登录时自动启动" target:self action:@selector(startup:)];
 login.frame=NSMakeRect(26,86,137,25);[v addSubview:login];
 showItem=[NSButton checkboxWithTitle:@"显示菜单栏图标" target:self action:@selector(changeMenuBar:)];
 showItem.frame=NSMakeRect(166,86,137,25);[v addSubview:showItem];
 [self syncMenuBar];
 NSBox *line=[[NSBox alloc]initWithFrame:NSMakeRect(28,66,380,1)];
 line.boxType=NSBoxSeparator;[v addSubview:line];
 button(v,@"恢复本组默认",20,17,115,@selector(reset));
 button(v,@"退出 Luma",235,17,99,@selector(quit));
 button(v,@"完成",340,17,76,@selector(done));
 [window center];
}
-(void)windowWillClose:(NSNotification *)n{
 if(n.object!=window)return;
 recording=-1;activeRecorder=nil;
 keyboardLevelSlider=nil;keyboardPercent=nil;
 logo=nil;access=nil;login=nil;status=nil;tip=nil;showItem=nil;
 for(int i=0;i<3;i++)buttons[i]=nil;
 window.delegate=nil;window=nil;
}
-(void)openSettings{
 [pop close];
 if(!window)[self makeWindow];
 [self refresh];[NSApp activateIgnoringOtherApps:YES];[window makeKeyAndOrderFront:nil];
}
-(void)refresh{
 BOOL ok=installTap();
 access.hidden=ok;
 login.state=SMAppService.mainAppService.status==SMAppServiceStatusEnabled;
 tip.stringValue=@"点击右侧按钮录入快捷键，按 Esc 取消。";
 [self keyboardChanged:keyboardLevel()];
 status.stringValue=ok?(keyboardEnabled && (device||connectKeyboard())?@"键盘背光 · 快捷键已启用":@"未找到内置背光键盘"):@"请授权后返回此窗口";
 for(int i=0;i<3;i++){
 NSUInteger x=[bindings[i] unsignedIntegerValue];
 buttons[i].title=[NSString stringWithFormat:@"%@  %@",mods(x),label(x&511)?:@"?"];
 buttons[i].state=NSControlStateValueOff;
 }
}
-(void)authorize{
 AXIsProcessTrustedWithOptions((__bridge CFDictionaryRef)@{(__bridge NSString*)kAXTrustedCheckOptionPrompt:@YES});
 [NSWorkspace.sharedWorkspace openURL:[NSURL URLWithString:@"x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility"]];
}
-(void)record:(NSButton *)sender{
 recording=-1;[self refresh];
 if(!installTap()){tip.stringValue=@"请先在辅助功能中授权当前应用。";return;}
 recording=sender.tag;activeRecorder=sender;sender.title=@"请按组合键";
 tip.stringValue=@"按住 ⌃、⌥ 或 ⌘ 再按主键，⇧ 留给微调。";
}
-(void)capture:(int)key flags:(NSUInteger)m{
 if(key==53){recording=-1;[self refresh];return;}
 if(!label(key)||!(m&(ctrl|opt|cmd))||(m&shift)){
 tip.stringValue=@"请使用修饰键搭配字母、数字、方向键或亮度键。";return;
 }
 NSUInteger x=chord(key,m);
 if([self usedByDisplay:x]){
    tip.stringValue=@"该快捷键已用于显示器，请换一个。";return;
 }
 NSInteger other=matchAction(bindings,x);
 if(other>=0 && other!=recording){tip.stringValue=@"此组合已绑定其他操作，请换一个。";return;}
 if(conflict(key,m,recording<6 && recording%3!=Toggle)||(key<Dim && (m&(cmd|opt|ctrl))==cmd)){
 tip.stringValue=@"与系统或应用常用快捷键冲突，请换一个。";return;
 }
 NSMutableArray *a=bindings.mutableCopy;a[recording]=@(x);bindings=a;
 [prefs setObject:bindings forKey:@"keys"];recording=-1;[self refresh];

}
-(BOOL)usedByDisplay:(NSUInteger)code{
 NSDictionary *display=[prefs persistentDomainForName:@"cn.misayaklay.Lux"];
 NSDictionary *map=display[@"screenShortcuts"];
 if(!map)map=[prefs dictionaryForKey:@"screenShortcuts"];
 for(NSArray *set in map.allValues)if(matchAction(set,code)>=0)return YES;
 return !map[@"pointer"] && (code==chord(125,ctrl|opt)||code==chord(126,ctrl|opt)||code==chord(45,ctrl|opt));
}
-(void)startup:(NSButton *)sender{
 NSError *err=nil;
 if(sender.state)[SMAppService.mainAppService registerAndReturnError:&err];
 else [SMAppService.mainAppService unregisterAndReturnError:&err];
 [self refresh];
 if(err||SMAppService.mainAppService.status==SMAppServiceStatusRequiresApproval)
 tip.stringValue=@"请移入「应用程序」，并检查系统的「登录项」。";
}
-(void)reset{
 recording=-1;
 for(NSNumber *b in defaultsKeys())if([self usedByDisplay:b.unsignedIntegerValue]){
   tip.stringValue=@"默认键与屏幕快捷键冲突，请先更改屏幕快捷键。";return;
 }
 bindings=defaultsKeys();[prefs removeObjectForKey:@"keys"];[self refresh];}
-(void)done{[window close];}
-(void)quit{[NSApp terminate:nil];}
@end
int main(int argc,const char **argv){@autoreleasepool{
 [LumaApplication sharedApplication];app=[Luma new];NSApp.delegate=app;[NSApp run];return 0;
}}
