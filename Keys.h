#pragma once
#import <Cocoa/Cocoa.h>
#import <IOKit/hidsystem/ev_keymap.h>
static const NSUInteger ctrl=NSEventModifierFlagControl, opt=NSEventModifierFlagOption,
 cmd=NSEventModifierFlagCommand, shift=NSEventModifierFlagShift;
enum {Dim=256, Bright, Down=0, Up=1, Toggle=2};
static const int keys[]={0,11,8,2,14,3,5,4,34,38,40,37,46,45,31,35,12,15,1,17,32,9,13,7,16,6,29,18,19,20,21,23,22,26,28,25,33,30,27,24,43,47,44,122,120,99,118,96,97,98,100,101,109,103,111,123,124,125,126,Dim,Bright};
static NSString *label(int k){
 NSArray *labels=[@"A B C D E F G H I J K L M N O P Q R S T U V W X Y Z 0 1 2 3 4 5 6 7 8 9 [ ] − = , . / F1 F2 F3 F4 F5 F6 F7 F8 F9 F10 F11 F12 ← → ↓ ↑ 亮度− 亮度+" componentsSeparatedByString:@" "];
 for(size_t i=0;i<sizeof(keys)/sizeof(*keys);i++)if(keys[i]==k)return labels[i];
 return nil;
}
static NSString *mods(NSUInteger m){
 return [NSString stringWithFormat:@"%@%@%@%@",m&ctrl?@"⌃":@"",m&opt?@"⌥":@"",m&shift?@"⇧":@"",m&cmd?@"⌘":@""];
}
static NSUInteger chord(int k,NSUInteger m){return k|(m&(ctrl|opt|cmd|shift));}
static NSArray *defaultsKeys(void){return @[@(chord(Dim,ctrl|opt)),@(chord(Bright,ctrl|opt)),@(chord(29,ctrl|opt))];}
static NSInteger matchAction(NSArray *bindings,NSUInteger code){
 if((bindings.count!=3 && bindings.count!=6) || !(code&(ctrl|opt|cmd)))return -1;
 for(NSUInteger i=0;i<bindings.count;i++)if([bindings[i] unsignedIntegerValue]==(i>=Toggle?code:code&~shift))return i;
 return -1;
}
static inline double nextLevel(double b,int action,BOOL fine,double last){
 if(action==Toggle)return b>0?0:(last>0 && last<=1?last:0.5);
 return fmax(0,fmin(1,b+(action==Up?1.:-1.)/(fine?64.:16.)));
}
