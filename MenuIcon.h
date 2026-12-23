#pragma once
// Monochrome variant of J8. AppKit tints the template for both appearances.
static NSImage *lumaMenuIcon(void) {
    NSImage *image=[NSImage imageWithSize:NSMakeSize(18,18) flipped:NO drawingHandler:^BOOL(NSRect rect){
        NSBezierPath *mark=[NSBezierPath bezierPath];
        mark.windingRule=NSWindingRuleEvenOdd;
        [mark moveToPoint:NSMakePoint(1,14.5)];
        [mark curveToPoint:NSMakePoint(3,16.5) controlPoint1:NSMakePoint(1,16) controlPoint2:NSMakePoint(1.5,16.5)];
        [mark lineToPoint:NSMakePoint(4.25,16.5)];
        [mark lineToPoint:NSMakePoint(4.25,7)];
        [mark curveToPoint:NSMakePoint(5.5,5.75) controlPoint1:NSMakePoint(4.25,6) controlPoint2:NSMakePoint(4.5,5.75)];
        [mark lineToPoint:NSMakePoint(15.5,5.75)];
        [mark curveToPoint:NSMakePoint(17,4.25) controlPoint1:NSMakePoint(16.6,5.75) controlPoint2:NSMakePoint(17,5.35)];
        [mark lineToPoint:NSMakePoint(17,3)];
        [mark curveToPoint:NSMakePoint(15.5,1.5) controlPoint1:NSMakePoint(17,1.9) controlPoint2:NSMakePoint(16.6,1.5)];
        [mark lineToPoint:NSMakePoint(4,1.5)];
        [mark curveToPoint:NSMakePoint(1,4.5) controlPoint1:NSMakePoint(2,1.5) controlPoint2:NSMakePoint(1,2.5)];
        [mark closePath];
        for(int i=0;i<3;i++)
            [mark appendBezierPathWithRoundedRect:NSMakeRect(5.25+3.75*i,2.75,2.5,1.75) xRadius:.5 yRadius:.5];
        [NSColor.blackColor setFill];[mark fill];
        NSBezierPath *rays=[NSBezierPath bezierPath];
        rays.lineWidth=1.6;rays.lineCapStyle=NSLineCapStyleRound;
        for(int i=-1;i<=1;i++){
            [rays moveToPoint:NSMakePoint(10.25+2.65*i,i?8.75:10)];
            [rays lineToPoint:NSMakePoint(10.25+5*i,i?11.25:14.25)];
        }
        [NSColor.blackColor setStroke];[rays stroke];
        return YES;
    }];
    image.template=YES;
    return image;
}

