// Drawing coordinates are in points on a 320-wide sheet.
static void wire(CGFloat x,CGFloat y,CGFloat a,CGFloat b){
    UIBezierPath *path=[UIBezierPath bezierPath];
    [path moveToPoint:CGPointMake(x,y)];
    [path addLineToPoint:CGPointMake(a,b)];
    path.lineWidth=1.8;
    [path stroke];
}
static void ring(CGFloat x,CGFloat y,CGFloat r){
    UIBezierPath *path=[UIBezierPath bezierPathWithOvalInRect:CGRectMake(x-r,y-r,2*r,2*r)];
    path.lineWidth=1.8;
    [path stroke];
}
static void box(CGFloat x,CGFloat y,CGFloat w,CGFloat h){
    UIBezierPath *path=[UIBezierPath bezierPathWithRect:CGRectMake(x,y,w,h)];
    path.lineWidth=1.8;
    [path stroke];
}
static void mark(NSString *s,CGFloat x,CGFloat y){
    [s drawAtPoint:CGPointMake(x,y) withAttributes:@{NSFontAttributeName:[UIFont monospacedSystemFontOfSize:12 weight:UIFontWeightMedium],NSForegroundColorAttributeName:ink()}];
}
static void bulb(CGFloat x,CGFloat y,BOOL on){
    if(on){
        for(int i=0;i<12;i++){
            double a=M_PI*i/6;
            wire(x+18*cos(a),y+18*sin(a),x+24*cos(a),y+24*sin(a));
        }
    }
    ring(x,y,13);
    wire(x-9,y-9,x+9,y+9);
    wire(x-9,y+9,x+9,y-9);
}
static void contact(CGFloat x,CGFloat y,BOOL closed){
    ring(x-17,y,2);ring(x+17,y,2);
    wire(x-15,y,x+15,closed?y:y-15);
}
static void glyph(NSInteger index){
    switch(index){
        case 0:case 1:case 2:
            wire(-40,0,-19,0);if(index==2){ring(-17,0,2);ring(17,0,2);}else contact(0,0,index==1);wire(19,0,40,0);
            if(index==2){ring(17,-22,2);wire(19,-22,40,-22);wire(-15,0,15,-22);}
            break;
        case 3:case 4:case 5:
            wire(-40,0,-16,0);box(-16,-8,32,16);wire(16,0,40,0);
            if(index==4)wire(-16,0,16,0);
            if(index==5){wire(-23,19,23,-19);wire(23,-19,13,-17);wire(23,-19,20,-10);}
            break;
        case 6:case 7:
            wire(-40,0,-4,0);wire(4,0,40,0);
            wire(-4,-16,-4,16);wire(4,index==6?-16:-8,4,index==6?16:8);
            if(index==7)mark(@"+",-19,-21);
            break;
        case 8:
            wire(-40,0,-24,0);wire(24,0,40,0);
            for(int i=-18;i<24;i+=12)[[UIBezierPath bezierPathWithArcCenter:CGPointMake(i,0) radius:6 startAngle:M_PI endAngle:2*M_PI clockwise:YES] stroke];
            break;
        case 9:
            wire(-40,0,-13,0);bulb(0,0,NO);wire(13,0,40,0);break;
        case 10:case 11:case 12:case 13:
            wire(-40,0,-15,0);ring(0,0,15);wire(15,0,40,0);
            mark(@[@"A",@"V",@"M",@"G"][index-10],-4,-7);break;
        case 14:case 15:
            wire(-35,0,35,0);wire(0,-24,0,24);
            if(index==14)[[UIBezierPath bezierPathWithOvalInRect:CGRectMake(-4,-4,8,8)] fill];
            break;
        case 16:
            wire(0,-23,0,3);
            for(int i=0;i<3;i++)wire(-17+i*5,3+i*6,17-i*5,3+i*6);
            break;
        case 17:
            wire(-40,0,40,0);wire(-11,-13,-11,13);wire(-11,-13,11,0);wire(-11,13,11,0);wire(11,-13,11,13);break;
        case 18:box(-12,-19,24,38);wire(0,-30,0,-19);wire(0,19,0,30);mark(@"K",18,-7);break;
        case 19:wire(-38,0,38,0);ring(0,0,3);break;
    }
}
static UIImage *sheet(CGSize size,void (^draw)(CGContextRef)){
    UIGraphicsImageRenderer *renderer=[[UIGraphicsImageRenderer alloc]initWithSize:size];
    return [renderer imageWithActions:^(UIGraphicsImageRendererContext *ctx){
        [UIColor.whiteColor setFill];UIRectFill(CGRectMake(0,0,size.width,size.height));
        [[UIColor colorWithWhite:.86 alpha:1] setFill];
        for(int x=8;x<size.width;x+=12)for(int y=8;y<size.height;y+=12)UIRectFill(CGRectMake(x,y,1.3,1.3));
        [ink() set];draw(ctx.CGContext);
    }];
}
static UIImage *planImage(NSInteger kind,BOOL on){
    return sheet(CGSizeMake(320,196),^(CGContextRef c){
        if(kind==0){
            box(17,77,64,42);mark(@"24 V",34,90);
            wire(81,98,133,98);box(133,77,52,42);mark(@"K1",152,90);
            wire(185,98,249,98);bulb(262,98,on);mark(@"E1",255,130);
            wire(159,77,159,44);ring(159,38,6);wire(163,34,176,21);mark(@"S1",131,29);
            for(int x=99;x<=211;x+=112){wire(x,104,x+6,92);wire(x+6,104,x+12,92);}
            mark(@"Steuerung",126,141);
        }else if(kind==3){
            wire(27,22,294,22);wire(294,22,294,170);wire(294,170,111,170);
            wire(27,170,27,22);wire(27,170,51,170);wire(51,170,51,110);
            [[UIBezierPath bezierPathWithArcCenter:CGPointMake(51,170) radius:60 startAngle:-M_PI_2 endAngle:0 clockwise:YES]stroke];
            box(38,33,58,27);mark(@"UV K1",49,39);
            CGContextSetLineDash(c,0,(CGFloat[]){5,4},2);
            wire(96,46,177,46);wire(177,46,177,84);wire(127,46,127,148);
            CGContextSetLineDash(c,0,NULL,0);ring(127,154,6);wire(131,150,144,137);mark(@"S1",145,144);
            bulb(177,97,on);mark(@"E1",208,90);mark(@"Flur",238,32);
        }else{
            CGFloat a=kind==1?124:69,b=320-a;
            wire(34,26,291,26);wire(34,167,291,167);
            mark(@"+24 V",8,6);mark(@"0 V",9,173);
            wire(a,26,a,42);wire(a,80,a,100);box(a-10,100,20,30);wire(a,130,a,167);
            mark(@"S1",a-33,52);mark(@"K1",a-37,107);
            wire(b,26,b,kind==1?96:42);CGFloat y=kind==1?115:61;
            for(int i=0;i<2;i++){
                CGContextSaveGState(c);CGContextTranslateCTM(c,i?b:a,i?y:61);CGContextRotateCTM(c,M_PI_2);
                contact(0,0,on);CGContextRestoreGState(c);
            }
            wire(b,y+19,b,kind==1?134:110);CGFloat lamp=kind==1?147:123;
            bulb(b,lamp,on);wire(b,lamp+13,b,167);mark(@"E1",b+27,lamp-7);
            mark(@"K1",b+21,y-8);
            if(kind==1){CGContextSetLineDash(c,0,(CGFloat[]){4,3},2);wire(a+10,115,b+(on?0:7),115);}
            else{mark(@"A1",a+16,92);mark(@"A2",a+16,125);mark(@"13",b-26,33);mark(@"14",b-26,75);}
        }
    });
}
