#pragma once
#import "backlight.h"
static double keyboardLevel(void){
 if(!keyboardEnabled)return -1;
 if(!device && !connectKeyboard())return -1;
 double value=[client brightnessForKeyboard:device.unsignedLongLongValue];
 if(!(value>=0 && value<=1)){device=nil;return -1;}
 return value;
}
static double setKeyboardLevel(double old,double value){
 if(!keyboardEnabled || !device || old<0 || !(value>=0 && value<=1))return -1;
 if(![client setBrightness:value forKeyboard:device.unsignedLongLongValue]){device=nil;return -1;}
 if(old>0 && value==0)[prefs setDouble:old forKey:@"last"];
 return value;
}
static double stepKeyboard(int action,BOOL fine){
 double old=keyboardLevel();
 if(old<0)return -1;
 return setKeyboardLevel(old,nextLevel(old,action,fine,[prefs doubleForKey:@"last"]));
}

