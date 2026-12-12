#import "Diagramm.h"
static void line(CGContextRef c,CGFloat x,CGFloat y,CGFloat a,CGFloat b){CGContextMoveToPoint(c,x,y);CGContextAddLineToPoint(c,a,b);CGContextStrokePath(c);}
static void caption(NSString *text,CGFloat x,CGFloat y){
    [text drawAtPoint:CGPointMake(x,y) withAttributes:@{NSFontAttributeName:[UIFont monospacedSystemFontOfSize:11 weight:UIFontWeightMedium],NSForegroundColorAttributeName:UIColor.blackColor}];
}
@implementation SFDiagramm
- (void)drawRect:(CGRect)rect {
    CGContextRef c=UIGraphicsGetCurrentContext();
    CGFloat scale=MIN(self.bounds.size.width/288,self.bounds.size.height/118);
    CGContextTranslateCTM(c,(self.bounds.size.width-288*scale)/2,(self.bounds.size.height-118*scale)/2);
    CGContextScaleCTM(c,scale,scale);CGContextSetLineWidth(c,2);CGContextSetStrokeColorWithColor(c,UIColor.blackColor.CGColor);
    if(_contacts){
        line(c,17,60,56,60);line(c,56,60,82,43);line(c,85,60,157,60);line(c,157,60,192,60);
        CGContextStrokeEllipseInRect(c,CGRectMake(192,45,30,30));line(c,197,49,217,71);line(c,197,71,217,49);line(c,222,60,268,60);
        for(NSNumber *p in @[@56,@85,@126,@157]){CGRect r=CGRectMake(p.doubleValue-3,57,6,6);CGContextSetFillColorWithColor(c,UIColor.whiteColor.CGColor);CGContextFillEllipseInRect(c,r);CGContextStrokeEllipseInRect(c,r);}
        caption(@"S1",62,17);caption(@"S2",132,17);caption(@"H1",199,17);caption(@"+24 V",9,72);caption(@"0 V",247,72);
    }else{
        line(c,26,43,69,43);CGContextStrokeRect(c,CGRectMake(69,35,46,16));line(c,115,43,166,43);
        CGContextStrokeRect(c,CGRectMake(166,35,46,16));line(c,212,43,260,43);line(c,260,43,260,95);line(c,260,95,26,95);
        line(c,26,95,26,77);line(c,20,77,32,77);line(c,15,68,37,68);line(c,26,68,26,43);
        caption([NSString stringWithFormat:@"%.0f Ω",_r1],72,13);caption([NSString stringWithFormat:@"%.0f Ω",_r2],169,13);caption([NSString stringWithFormat:@"%.0f V",_volts],43,66);
    }
}
@end
