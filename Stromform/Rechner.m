#import "Werkzeuge.h"
#import "SFMath.h"

@implementation SFCalculator {
    NSMutableString *_expression;
    UILabel *_entry, *_result, *_message;
    UIButton *_use;
    NSString *_value;
    BOOL _finished, _fraction, _radians;
    UIButton *_angleKey, *_fractionKey;
}
- (void)viewDidLoad {
    [super viewDidLoad];
    self.title=@"Taschenrechner";
    self.view.backgroundColor=[UIColor colorWithWhite:.966 alpha:1];
    _expression=[NSMutableString string];
    UIScrollView *scroll=[UIScrollView new];scroll.translatesAutoresizingMaskIntoConstraints=NO;[self.view addSubview:scroll];
    UIStackView *keys=[UIStackView new];keys.axis=UILayoutConstraintAxisVertical;keys.spacing=6;keys.translatesAutoresizingMaskIntoConstraints=NO;[scroll addSubview:keys];
    UILayoutGuide *safe=self.view.safeAreaLayoutGuide,*content=scroll.contentLayoutGuide;
    [NSLayoutConstraint activateConstraints:@[[scroll.topAnchor constraintEqualToAnchor:safe.topAnchor],[scroll.bottomAnchor constraintEqualToAnchor:safe.bottomAnchor],[scroll.leadingAnchor constraintEqualToAnchor:safe.leadingAnchor],[scroll.trailingAnchor constraintEqualToAnchor:safe.trailingAnchor],[keys.leadingAnchor constraintEqualToAnchor:content.leadingAnchor constant:16],[keys.trailingAnchor constraintEqualToAnchor:content.trailingAnchor constant:-16],[keys.topAnchor constraintEqualToAnchor:content.topAnchor constant:10],[keys.bottomAnchor constraintEqualToAnchor:content.bottomAnchor constant:-12],[keys.widthAnchor constraintEqualToAnchor:scroll.frameLayoutGuide.widthAnchor constant:-32]]];
    UIStackView *display=[UIStackView new];display.axis=UILayoutConstraintAxisVertical;display.spacing=6;display.layoutMargins=UIEdgeInsetsMake(20,18,18,18);display.layoutMarginsRelativeArrangement=YES;
    display.backgroundColor=UIColor.blackColor;display.layer.cornerRadius=20;
    _entry=[UILabel new];_entry.textColor=UIColor.lightGrayColor;_entry.textAlignment=NSTextAlignmentRight;_entry.numberOfLines=2;_entry.font=[UIFont monospacedDigitSystemFontOfSize:17 weight:UIFontWeightRegular];
    _result=[UILabel new];_result.textColor=UIColor.whiteColor;_result.textAlignment=NSTextAlignmentRight;_result.font=[UIFont monospacedDigitSystemFontOfSize:38 weight:UIFontWeightMedium];_result.adjustsFontSizeToFitWidth=YES;_result.minimumScaleFactor=.45;
    [display addArrangedSubview:_entry];[display addArrangedSubview:_result];[keys addArrangedSubview:display];
    NSArray *rows=@[
        @[@"DEG",@"π",@"e",@"a⁄b",@"F⇄D"],
        @[@"sin",@"cos",@"tan",@"ln",@"log"],
        @[@"asin",@"acos",@"atan",@"√(",@"xʸ"],
        @[@"AC",@"(",@")",@"x²",@"⌫"],
        @[@"7",@"8",@"9",@"÷",@"%"],
        @[@"4",@"5",@"6",@"×",@"1/x"],
        @[@"1",@"2",@"3",@"−",@"±"],
        @[@"0",@",",@"+",@"="]];
    NSDictionary *names=@{@"AC":@"Alles löschen",@"⌫":@"Letzte Eingabe löschen",@"√(":@"Quadratwurzel, Klammer auf",@"±":@"Vorzeichen wechseln",@",":@"Dezimalkomma",@"=":@"Ergebnis"};
    __weak SFCalculator *weak=self;
    for(NSArray *row in rows){
        UIStackView *line=[UIStackView new];line.distribution=UIStackViewDistributionFillEqually;line.spacing=6;
        for(NSString *key in row){
            UIButtonConfiguration *cfg=[UIButtonConfiguration filledButtonConfiguration];cfg.title=key;cfg.cornerStyle=UIButtonConfigurationCornerStyleMedium;
            cfg.contentInsets=NSDirectionalEdgeInsetsMake(5,1,5,1);
            BOOL equal=[key isEqual:@"="];cfg.baseBackgroundColor=equal?UIColor.blackColor:UIColor.whiteColor;cfg.baseForegroundColor=equal?UIColor.whiteColor:UIColor.blackColor;
            if([rows indexOfObjectIdenticalTo:row]<3)cfg.baseBackgroundColor=[UIColor colorWithWhite:.895 alpha:1];
            UIButton *b=[UIButton buttonWithConfiguration:cfg primaryAction:[UIAction actionWithHandler:^(UIAction *a){[weak press:key];}]];
            if([key isEqual:@"DEG"])_angleKey=b;
            if([key isEqual:@"F⇄D"])_fractionKey=b;
            b.accessibilityLabel=names[key]?:key;b.accessibilityIdentifier=[@"key." stringByAppendingString:key];[line addArrangedSubview:b];[b.heightAnchor constraintGreaterThanOrEqualToConstant:48].active=YES;
        }[keys addArrangedSubview:line];
    }
    _message=[UILabel new];_message.numberOfLines=0;_message.font=[UIFont preferredFontForTextStyle:UIFontTextStyleFootnote];[keys addArrangedSubview:_message];
    if(self.adopt){
        _use=[UIButton buttonWithType:UIButtonTypeSystem];[_use setTitle:@"Ergebnis als Antwort übernehmen" forState:UIControlStateNormal];[_use addTarget:self action:@selector(use) forControlEvents:UIControlEventTouchUpInside];[_use.heightAnchor constraintGreaterThanOrEqualToConstant:44].active=YES;[keys addArrangedSubview:_use];
    }
    [self refresh:NO];
}
- (void)use{
    if(!_value || !self.adopt)return;
    NSNumberFormatter *format=[NSNumberFormatter new];
    format.locale=[NSLocale localeWithLocaleIdentifier:@"de_DE"]; format.numberStyle=NSNumberFormatterDecimalStyle;
    format.usesGroupingSeparator=NO;format.usesSignificantDigits=YES;format.maximumSignificantDigits=12;
    double v=[[_value stringByReplacingOccurrencesOfString:@"," withString:@"."] doubleValue];
    self.adopt([format stringFromNumber:@(v)]?:_value);[self.navigationController popViewControllerAnimated:YES];
}
- (void)press:(NSString *)k{
    if([k isEqual:@"DEG"]||[k isEqual:@"F⇄D"]){
        if([k isEqual:@"DEG"])_radians=!_radians;else _fraction=!_fraction;
        UIButtonConfiguration *cfg=_angleKey.configuration;cfg.title=_radians?@"RAD":@"DEG";_angleKey.configuration=cfg;
        _angleKey.accessibilityLabel=cfg.title;
        cfg=_fractionKey.configuration;cfg.baseBackgroundColor=_fraction?UIColor.blackColor:[UIColor colorWithWhite:.895 alpha:1];cfg.baseForegroundColor=_fraction?UIColor.whiteColor:UIColor.blackColor;_fractionKey.configuration=cfg;
        [self refresh:NO];return;
    }
    if([k isEqual:@"AC"]){[_expression setString:@""];_finished=NO;}
    else if([k isEqual:@"⌫"]){if(_expression.length)[_expression deleteCharactersInRange:NSMakeRange(_expression.length-1,1)];_finished=NO;}
    else if([k isEqual:@"="]){[self refresh:YES];_finished=_value!=nil;return;}
    else if([k isEqual:@"±"]){
        if (_value.length) {
            double opposite=-[[_value stringByReplacingOccurrencesOfString:@"," withString:@"."] doubleValue];
            NSString *number=[[NSString stringWithFormat:@"%.12g",opposite==0?0:opposite] stringByReplacingOccurrencesOfString:@"." withString:@","];
            [_expression setString:number];
        } else if ([_expression isEqual:@"−"]) [_expression setString:@""];
        else if (_expression.length<120) [_expression appendString:@"−"];
        _finished=NO;
    }else{
        BOOL function=[@[@"sin",@"cos",@"tan",@"asin",@"acos",@"atan",@"ln",@"log"] containsObject:k];
        BOOL startsFactor=function||[@[@"π",@"e",@"(",@"√("] containsObject:k];
        if(_finished){
            BOOL op=[@[@"+",@"−",@"×",@"÷",@"%",@"xʸ",@"x²",@"a⁄b",@"1/x"] containsObject:k];
            if(!op)[_expression setString:@""];
            else if(_value && ![k isEqual:@"1/x"])[_expression setString:[NSString stringWithFormat:@"(%@)",_expression]];
            _finished=NO;
        }
        if(_expression.length>=120)return;
        if([k isEqual:@"1/x"]){
            if(_expression.length)[_expression setString:[NSString stringWithFormat:@"1÷(%@)",_expression]];
            else [_expression appendString:@"1÷("];
        }else{
            if([k isEqual:@"a⁄b"]){k=@"⁄";_fraction=YES;
                UIButtonConfiguration *cfg=_fractionKey.configuration;cfg.baseBackgroundColor=UIColor.blackColor;cfg.baseForegroundColor=UIColor.whiteColor;_fractionKey.configuration=cfg;}
            if([k isEqual:@"xʸ"])k=@"^";
            if([k isEqual:@"x²"])k=@"^2";
            if(function)k=[k stringByAppendingString:@"("];
            if(_expression.length){
                unichar last=[_expression characterAtIndex:_expression.length-1];
                BOOL digit=last>='0'&&last<='9';
                BOOL closed=last==')'||last==0x03c0||last=='e';
                if((startsFactor&&(digit||closed))||(closed&&[k rangeOfCharacterFromSet:NSCharacterSet.decimalDigitCharacterSet].location!=NSNotFound && ![k hasPrefix:@"^"]))[_expression appendString:@"×"];
            }
            [_expression appendString:k];
        }
    }[self refresh:NO];
}
- (void)refresh:(BOOL)explicit {
    NSString *s=[_expression stringByReplacingOccurrencesOfString:@"×" withString:@"*"];
    s=[s stringByReplacingOccurrencesOfString:@"÷" withString:@"/"];s=[s stringByReplacingOccurrencesOfString:@"−" withString:@"-"];s=[s stringByReplacingOccurrencesOfString:@"√(" withString:@"sqrt("];
    s=[s stringByReplacingOccurrencesOfString:@"π" withString:@"pi"];
    s=[s stringByReplacingOccurrencesOfString:@"⁄" withString:@":"];
    double v=0;BOOL ok=SFScientific(s.UTF8String,!_radians,&v);
    _value=ok?[[NSString stringWithFormat:@"%.12g",v] stringByReplacingOccurrencesOfString:@"." withString:@","]:nil;
    _entry.text=_expression.length?[_expression copy]:@" ";
    _result.text=_value?:(_expression.length?@"…":@"0");
    long long n=0,d=0;
    BOOL ratio=ok&&_fraction&&SFFraction(v,&n,&d)&&d>1;
    if(ratio)_result.text=[NSString stringWithFormat:@"%lld ⁄ %lld",n,d];
    _result.accessibilityIdentifier=@"calculator.result";
    _use.enabled=ok;
    _message.text=explicit&&!ok?@"Term unvollständig oder nicht definiert. Prüfe Klammern, Divisor und Wertebereich.":(ratio?[NSString stringWithFormat:@"≈ %@",_value]:@"a⁄b setzt den Bruchstrich. F⇄D wechselt die Anzeige.");
}
@end
