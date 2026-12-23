#pragma once
static CGEventRef handle(CGEventTapProxy proxy,CGEventType type,CGEventRef event,void *ctx){
 if(type==kCGEventTapDisabledByTimeout||type==kCGEventTapDisabledByUserInput){
 memset(held,0,sizeof held);CGEventTapEnable(tap,true);return event;
 }
 @autoreleasepool {
#ifdef MISAYA
 if(NSApp.modalWindow){memset(held,0,sizeof held);return event;}
#endif
 BOOL down,repeat;
 int key;
 if(type==(CGEventType)NSEventTypeSystemDefined){
 NSEvent *e=[NSEvent eventWithCGEvent:event];
 if(e.subtype!=8)return event;
 int raw=(e.data1>>16)&65535,state=(e.data1>>8)&255;
 if(raw!=NX_KEYTYPE_BRIGHTNESS_DOWN && raw!=NX_KEYTYPE_BRIGHTNESS_UP)return event;
 if(state!=0xa && state!=0xb)return event;
 key=raw==NX_KEYTYPE_BRIGHTNESS_DOWN?Dim:Bright;
 down=state==0xa;repeat=(e.data1&1)!=0;
 }else{
 key=(int)CGEventGetIntegerValueField(event,kCGKeyboardEventKeycode);
 if(key<0||key>=256)return event;
 down=type==kCGEventKeyDown;
 repeat=CGEventGetIntegerValueField(event,kCGKeyboardEventAutorepeat)!=0;
 }
 if(!down){
    BOOL used=held[key];held[key]=NO;
#ifndef LUMA_KEYS_ONLY
    if(displayEnabled && !used && key>=Dim)[app systemBrightnessReleased];
#endif
    return used?NULL:event;
 }
 NSUInteger flags=CGEventGetFlags(event);
 if(recording>=0 && NSApp.isActive){
 if(!repeat && !held[key])[app capture:key flags:flags];
 held[key]=YES;return NULL;
 }
 if(!(flags&(ctrl|opt|cmd)))return held[key]?NULL:event;
#if defined(MISAYA) || defined(LUMA_KEYS_ONLY)
 NSInteger action=keyboardEnabled?matchAction(bindings,chord(key,flags)):-1;
#else
 NSInteger action=-1;
#endif
#ifndef LUMA_KEYS_ONLY
 if(displayEnabled && action<0 && routeScreen(chord(key,flags),held[key]||repeat)){held[key]=YES;return NULL;}
#endif
 if(action<0)return held[key]?NULL:event;
#if defined(MISAYA) || defined(LUMA_KEYS_ONLY)
 BOOL skip=action==Toggle && (held[key]||repeat);
 held[key]=YES;
 if(!skip)dispatch_async(dispatch_get_main_queue(),^{adjust((int)action,(flags&shift)!=0);});
 return NULL;
#else
 return event;
#endif
 }
}
static BOOL installTap(void){
#ifdef MISAYA
 if(suspended)return NO;
#endif
 if(tap){if(!CGEventTapIsEnabled(tap))CGEventTapEnable(tap,true);return CGEventTapIsEnabled(tap);}
 if(!AXIsProcessTrusted())return NO;
 tap=CGEventTapCreate(kCGSessionEventTap,kCGHeadInsertEventTap,kCGEventTapOptionDefault,
 CGEventMaskBit(NSEventTypeSystemDefined)|CGEventMaskBit(kCGEventKeyDown)|CGEventMaskBit(kCGEventKeyUp),handle,NULL);
 if(!tap)return NO;
 CFRunLoopSourceRef source=CFMachPortCreateRunLoopSource(NULL,tap,0);
 CFRunLoopAddSource(CFRunLoopGetMain(),source,kCFRunLoopCommonModes);
 CFRelease(source);CGEventTapEnable(tap,true);return CGEventTapIsEnabled(tap);
}

static BOOL conflict(int key,NSUInteger flags,BOOL fine){
 if(key>=Dim)return NO;
 CFArrayRef raw=NULL;
 if(CopySymbolicHotKeys(&raw)!=noErr||!raw)return NO;
 NSArray *system=CFBridgingRelease(raw);
 NSUInteger m=(flags&ctrl?controlKey:0)|(flags&cmd?cmdKey:0)|(flags&opt?optionKey:0);
 for(NSDictionary *item in system){
 if(![item[(__bridge NSString *)kHISymbolicHotKeyEnabled] boolValue])continue;
 if([item[(__bridge NSString *)kHISymbolicHotKeyCode] intValue]!=key)continue;
 NSUInteger x=[item[(__bridge NSString *)kHISymbolicHotKeyModifiers] unsignedIntegerValue];
 if(x==m||(fine&&x==(m|shiftKey)))return YES;
 }
 return NO;
}
static NSTextField *text(NSView *v,NSString *s,int x,int y,int w,int size,BOOL bold){
 NSTextField *t=[NSTextField labelWithString:s];t.frame=NSMakeRect(x,y,w,size+8);
 t.font=[NSFont systemFontOfSize:size weight:bold?NSFontWeightSemibold:NSFontWeightRegular];
 if(!bold)t.textColor=NSColor.secondaryLabelColor;[v addSubview:t];return t;
}
static NSButton *button(NSView *v,NSString *s,int x,int y,int w,SEL method){
 NSButton *b=[NSButton buttonWithTitle:s target:app action:method];b.frame=NSMakeRect(x,y,w,32);[v addSubview:b];return b;
}
