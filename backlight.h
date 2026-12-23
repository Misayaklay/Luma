#import <Cocoa/Cocoa.h>
#import <dlfcn.h>
@interface KB:NSObject
-(NSArray *)copyKeyboardBacklightIDs;
-(BOOL)isKeyboardBuiltIn:(uint64_t)k;
-(float)brightnessForKeyboard:(uint64_t)k;
-(BOOL)setBrightness:(float)b forKeyboard:(uint64_t)k;
@end
static KB *client;
static NSNumber *device;
static BOOL connectKeyboard(void){
 static dispatch_once_t once;
 dispatch_once(&once,^{dlopen("/System/Library/PrivateFrameworks/CoreBrightness.framework/CoreBrightness",RTLD_NOW);});
 client=[NSClassFromString(@"KeyboardBrightnessClient") new];
 NSArray *list=[client copyKeyboardBacklightIDs];
 for(NSNumber *n in list) if([client isKeyboardBuiltIn:n.unsignedLongLongValue]){device=n;return YES;}
 return NO;
}
