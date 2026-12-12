// Eight terminals. Each bit in the result represents one switch combination.
static BOOL connected(NSArray<NSArray *> *links,int state,int target){
    unsigned reached=1;
    for(int pass=0;pass<8;pass++){
        unsigned old=reached;
        for(NSArray *pair in links){
            unsigned ends=(1u<<[pair[0] intValue])|(1u<<[pair[1] intValue]);
            if(reached&ends)reached|=ends;
        }
        if((state&1)&&(reached&12))reached|=12;
        if((state&2)&&(reached&48))reached|=48;
        if(old==reached)break;
    }
    return reached&(1u<<target);
}
static int lightState(NSArray *links,int state){
    if(connected(links,state,1))return -1;
    BOOL a=connected(links,state,6),b=connected(links,state,7);
    NSMutableArray *reverse=[links mutableCopy];
    [reverse addObject:@[@0,@1]];
    return (a&&!b&&connected(reverse,state,7))||(b&&!a&&connected(reverse,state,6));
}
static CGPoint terminal(int i){
    return (CGPoint[]){{28,62},{28,180},{112,62},{208,62},{112,180},{208,180},{292,62},{292,180}}[i];
}
@interface SFBoard : UIView
@property(nonatomic,strong) NSMutableArray *links;
@property(nonatomic) int selected,state,goal;
@property(nonatomic,strong) UILabel *feedback;
@property(nonatomic,strong) UIButton *check;
@property(nonatomic,copy) void (^won)(void);
@end
@implementation SFBoard
- (instancetype)init{
    if((self=[super initWithFrame:CGRectZero])){
        self.backgroundColor=UIColor.whiteColor;self.layer.cornerRadius=18;self.clipsToBounds=YES;
        _links=[NSMutableArray array];_selected=-1;
        for(int i=0;i<8;i++){
            UIButton *pin=[UIButton buttonWithType:UIButtonTypeSystem];
            pin.tag=i;
            pin.accessibilityLabel=@[@"Plus",@"Minus",@"S1 links",@"S1 rechts",@"S2 links",@"S2 rechts",@"Lampe oben",@"Lampe unten"][i];
            pin.accessibilityIdentifier=[NSString stringWithFormat:@"pin.%d",i];
            [pin addTarget:self action:@selector(pick:) forControlEvents:UIControlEventTouchUpInside];
            [self addSubview:pin];
        }
    }
    return self;
}
- (void)layoutSubviews{
    [super layoutSubviews];
    for(UIView *pin in self.subviews){
        CGPoint point=terminal((int)pin.tag);
        pin.bounds=CGRectMake(0,0,44,44);
        pin.center=CGPointMake(point.x*self.bounds.size.width/320,point.y*self.bounds.size.height/240);
    }
}
- (void)pick:(UIButton *)pin{
    int i=(int)pin.tag;
    if(_selected<0)_selected=i;
    else{
        if(i!=_selected){
            NSArray *pair=@[@(MIN(i,_selected)),@(MAX(i,_selected))];
            if([_links containsObject:pair])[_links removeObject:pair];
            else [_links addObject:pair];
        }
        _selected=-1;
    }
    [self refresh];
}
- (void)refresh{
    [self setNeedsDisplay];
    int status=lightState(_links,_state);
    _feedback.text=_selected>=0?@"Tippe auf den zweiten Anschluss.":status<0?@"Kurzschluss im Modell. Plus und Minus sind direkt verbunden.":status?@"E1 leuchtet. Der Stromkreis ist geschlossen.":@"E1 ist aus.";
}
- (void)verify{
    for(int s=0;s<4;s++){
        int result=lightState(_links,s);
        if(result!=((_goal>>s)&1)){
            _state=s;_selected=-1;[self refresh];
            if(result>=0)_feedback.text=[NSString stringWithFormat:@"S1 %@, S2 %@. Hier soll E1 %@.",s&1?@"zu":@"offen",s&2?@"zu":@"offen",result?@"aus sein":@"leuchten"];
            return;
        }
    }
    _feedback.text=@"Gelöst! Alle vier Schalterstellungen stimmen.";
    if(self.won)self.won();
}
- (void)drawRect:(CGRect)rect{
    UIImage *drawing=sheet(CGSizeMake(320,240),^(CGContextRef ctx){
        mark(@"12 V",11,113);mark(@"+",24,32);mark(@"−",24,195);
        mark(@"E1",265,91);
        wire(292,62,292,108);wire(292,134,292,180);
        bulb(292,121,lightState(self.links,self.state)==1);
        for(int i=0;i<2;i++){
            int y=i?180:62;
            wire(112,y,141,y);wire(179,y,208,y);
            contact(160,y,self.state&(1<<i));
            mark(i?@"S2":@"S1",152,y-36);
        }
        for(NSArray *pair in self.links){
            CGPoint a=terminal([pair[0] intValue]),b=terminal([pair[1] intValue]);
            UIBezierPath *path=[UIBezierPath bezierPath];[path moveToPoint:a];
            CGFloat bow=a.y==b.y?(a.y<100?-40:40):0;
            [path addQuadCurveToPoint:b controlPoint:CGPointMake((a.x+b.x)/2+(a.x==b.x?36:0),(a.y+b.y)/2+bow)];
            [UIColor.whiteColor setStroke];path.lineWidth=7;[path stroke];
            [ink() setStroke];path.lineWidth=3;[path stroke];
        }
        for(int i=0;i<8;i++){
            CGPoint p=terminal(i);
            [UIColor.whiteColor setFill];[[UIBezierPath bezierPathWithOvalInRect:CGRectMake(p.x-10,p.y-10,20,20)]fill];
            ring(p.x,p.y,9);ring(p.x,p.y,4);
            if(i==self.selected)ring(p.x,p.y,15);
        }
    });
    [drawing drawInRect:self.bounds];
}
@end
