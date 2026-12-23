#import "Keys.h"
#include <assert.h>
int main(){@autoreleasepool{
 NSArray *a=defaultsKeys();
 assert(matchAction(a,chord(Dim,ctrl|opt))==Down);
 assert(matchAction(a,chord(Bright,ctrl|opt|shift))==Up);
 assert(matchAction(a,chord(Bright,ctrl))==-1);
 assert(matchAction(a,chord(Dim,0))==-1);
 assert(matchAction(a,chord(29,ctrl|opt))==Toggle);
 assert(matchAction(a,chord(29,ctrl|opt|shift))==-1);
 for(int n=0;n<=64;n++){
 double b=n/64.;
 assert(nextLevel(b,Down,YES,0)==fmax(0,b-1./64));
 assert(nextLevel(b,Up,NO,0)==fmin(1,b+1./16));
 if(n){assert(nextLevel(b,Toggle,NO,0)==0);assert(nextLevel(0,Toggle,NO,b)==b);}
 }
 assert(nextLevel(0,Toggle,NO,0)==.5);
 for(size_t i=0;i<sizeof(keys)/sizeof(*keys);i++)assert(label(keys[i]));
 assert([label(Bright) isEqual:@"亮度+"]);
 puts("PASS: shortcuts, Shift, limits, toggle, recall and key labels");
}}
