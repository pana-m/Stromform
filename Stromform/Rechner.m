#import "Werkzeuge.h"
#import "SFMath.h"

@implementation SFCalculator {
    NSMutableString *_expression;
    UILabel *_entry, *_result, *_message;
    UIButton *_use;
    NSString *_value;
    BOOL _finished;
}
- (void)viewDidLoad {
    [super viewDidLoad];
    self.title=@"Taschenrechner";
    self.view.backgroundColor=[UIColor colorWithWhite:.966 alpha:1];
    _expression=[NSMutableString string];
    UIScrollView *scroll=[UIScrollView new];scroll.translatesAutoresizingMaskIntoConstraints=NO;[self.view addSubview:scroll];
    UIStackView *keys=[UIStackView new];keys.axis=UILayoutConstraintAxisVertical;keys.spacing=8;keys.translatesAutoresizingMaskIntoConstraints=NO;[scroll addSubview:keys];
    UILayoutGuide *safe=self.view.safeAreaLayoutGuide,*content=scroll.contentLayoutGuide;
    [NSLayoutConstraint activateConstraints:@[[scroll.topAnchor constraintEqualToAnchor:safe.topAnchor],[scroll.bottomAnchor constraintEqualToAnchor:safe.bottomAnchor],[scroll.leadingAnchor constraintEqualToAnchor:safe.leadingAnchor],[scroll.trailingAnchor constraintEqualToAnchor:safe.trailingAnchor],[keys.leadingAnchor constraintEqualToAnchor:content.leadingAnchor constant:16],[keys.trailingAnchor constraintEqualToAnchor:content.trailingAnchor constant:-16],[keys.topAnchor constraintEqualToAnchor:content.topAnchor constant:10],[keys.bottomAnchor constraintEqualToAnchor:content.bottomAnchor constant:-12],[keys.widthAnchor constraintEqualToAnchor:scroll.frameLayoutGuide.widthAnchor constant:-32]]];
    UIStackView *display=[UIStackView new];display.axis=UILayoutConstraintAxisVertical;display.spacing=6;display.layoutMargins=UIEdgeInsetsMake(20,18,18,18);display.layoutMarginsRelativeArrangement=YES;
    display.backgroundColor=UIColor.blackColor;display.layer.cornerRadius=20;
    _entry=[UILabel new];_entry.textColor=UIColor.lightGrayColor;_entry.textAlignment=NSTextAlignmentRight;_entry.numberOfLines=2;_entry.font=[UIFont monospacedDigitSystemFontOfSize:17 weight:UIFontWeightRegular];
    _result=[UILabel new];_result.textColor=UIColor.whiteColor;_result.textAlignment=NSTextAlignmentRight;_result.font=[UIFont monospacedDigitSystemFontOfSize:38 weight:UIFontWeightMedium];_result.adjustsFontSizeToFitWidth=YES;_result.minimumScaleFactor=.45;
    [display addArrangedSubview:_entry];[display addArrangedSubview:_result];[keys addArrangedSubview:display];
    NSArray *rows=@[@[@"AC",@"(",@")",@"⌫"],@[@"√(",@"%",@"±",@"÷"],@[@"7",@"8",@"9",@"×"],@[@"4",@"5",@"6",@"−"],@[@"1",@"2",@"3",@"+"],@[@"0",@",",@"="]];
    NSDictionary *names=@{@"AC":@"Alles löschen",@"⌫":@"Letzte Eingabe löschen",@"√(":@"Quadratwurzel, Klammer auf",@"±":@"Vorzeichen wechseln",@",":@"Dezimalkomma",@"=":@"Ergebnis"};
    __weak SFCalculator *weak=self;
    for(NSArray *row in rows){
        UIStackView *line=[UIStackView new];line.distribution=UIStackViewDistributionFillEqually;line.spacing=8;
        for(NSString *key in row){
            UIButtonConfiguration *cfg=[UIButtonConfiguration filledButtonConfiguration];cfg.title=key;cfg.cornerStyle=UIButtonConfigurationCornerStyleMedium;
            BOOL equal=[key isEqual:@"="];cfg.baseBackgroundColor=equal?UIColor.blackColor:UIColor.whiteColor;cfg.baseForegroundColor=equal?UIColor.whiteColor:UIColor.blackColor;
            UIButton *b=[UIButton buttonWithConfiguration:cfg primaryAction:[UIAction actionWithHandler:^(UIAction *a){[weak press:key];}]];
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
        if(_finished){
            BOOL op=[@[@"+",@"−",@"×",@"÷",@"%"] containsObject:k];
            [_expression setString:op?(_value?:@""):@""];_finished=NO;
        }
        if(_expression.length<120)[_expression appendString:k];
    }[self refresh:NO];
}
- (void)refresh:(BOOL)explicit {
    NSString *s=[_expression stringByReplacingOccurrencesOfString:@"×" withString:@"*"];
    s=[s stringByReplacingOccurrencesOfString:@"÷" withString:@"/"];s=[s stringByReplacingOccurrencesOfString:@"−" withString:@"-"];s=[s stringByReplacingOccurrencesOfString:@"√(" withString:@"sqrt("];
    double v=0;BOOL ok=SFEvaluate(s.UTF8String,&v);
    _value=ok?[[NSString stringWithFormat:@"%.12g",v] stringByReplacingOccurrencesOfString:@"." withString:@","]:nil;
    _entry.text=_expression.length?_expression:@" ";
    _result.text=_value?:(_expression.length?@"…":@"0");
    _result.accessibilityIdentifier=@"calculator.result";
    _use.enabled=ok;
    _message.text=explicit&&!ok?@"Term unvollständig oder nicht definiert. Prüfe Klammern, Divisor und Wurzel.":@"";
}
@end
