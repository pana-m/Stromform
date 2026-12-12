#import <UIKit/UIKit.h>
#import "Kurs.h"
#import "Diagramm.h"
#import <math.h>

typedef NS_ENUM(NSInteger, SFSicht){SFHeute,SFPfad,SFPruefung,SFStand,SFLektion,SFFall,SFRunde,SFBericht,SFLabor,SFQuellen};
static UIColor *ink(void){return [UIColor colorWithWhite:.075 alpha:1];}
static UIColor *paper(void){return [UIColor colorWithWhite:.966 alpha:1];}
static NSString *fmtNum(double x){return [[NSString stringWithFormat:@"%.2f",x] stringByReplacingOccurrencesOfString:@"." withString:@","];}
static NSString *valueText(id v,NSDictionary *q){
    if([v isKindOfClass:NSArray.class])return [v componentsJoinedByString:@" → "];
    if([q[@"type"] isEqual:@"calc"]){
        NSString *s=[[v description] stringByReplacingOccurrencesOfString:@"." withString:@","];
        return [NSString stringWithFormat:@"%@ %@",s,q[@"unit"]?:@""];
    }
    return [v description]?:@"";
}
@interface SFPage:UIViewController <UITextFieldDelegate>
@property(nonatomic) SFSicht mode;
@property(nonatomic,strong) NSDictionary *object;
@property(nonatomic,strong) UIScrollView *scroll;
@property(nonatomic,strong) UIStackView *stack;
@property(nonatomic,strong) UIButton *submitButton;
@property(nonatomic,strong) UILabel *labResult;
@property(nonatomic,strong) SFDiagramm *diagram;
@property(nonatomic,strong) NSMutableArray<UILabel*> *labLabels;
@property(nonatomic) NSInteger filter;
@property(nonatomic) double volts,r1,r2;
+ (instancetype)page:(SFSicht)mode object:(NSDictionary *)obj;
@end
typedef void(^SFAction)(SFPage *p);

@implementation SFPage
+ (instancetype)page:(SFSicht)mode object:(NSDictionary *)obj{
    SFPage *p=[self new];p.mode=mode;p.object=obj;p.volts=24;p.r1=20;p.r2=40;return p;
}
- (SFKurs *)kurs{return SFKurs.shared;}
- (void)viewDidLoad{
    [super viewDidLoad];self.view.backgroundColor=paper();
    _scroll=[UIScrollView new];_scroll.translatesAutoresizingMaskIntoConstraints=NO;_scroll.keyboardDismissMode=UIScrollViewKeyboardDismissModeOnDrag;
    [self.view addSubview:_scroll];
    _stack=[UIStackView new];_stack.axis=UILayoutConstraintAxisVertical;_stack.spacing=12;_stack.translatesAutoresizingMaskIntoConstraints=NO;
    [_scroll addSubview:_stack];UILayoutGuide *safe=self.view.safeAreaLayoutGuide,*content=_scroll.contentLayoutGuide;
    [NSLayoutConstraint activateConstraints:@[
        [_scroll.topAnchor constraintEqualToAnchor:safe.topAnchor],[_scroll.leadingAnchor constraintEqualToAnchor:safe.leadingAnchor],
        [_scroll.trailingAnchor constraintEqualToAnchor:safe.trailingAnchor],[_scroll.bottomAnchor constraintEqualToAnchor:self.view.keyboardLayoutGuide.topAnchor],
        [_stack.topAnchor constraintEqualToAnchor:content.topAnchor constant:14],[_stack.bottomAnchor constraintEqualToAnchor:content.bottomAnchor constant:-30],
        [_stack.leadingAnchor constraintEqualToAnchor:content.leadingAnchor constant:20],[_stack.trailingAnchor constraintEqualToAnchor:content.trailingAnchor constant:-20],
        [_stack.widthAnchor constraintEqualToAnchor:_scroll.frameLayoutGuide.widthAnchor constant:-40]
    ]];
}
- (void)viewWillAppear:(BOOL)animated{[super viewWillAppear:animated];[self render];}
- (UILabel *)label:(NSString *)s size:(CGFloat)size weight:(UIFontWeight)weight{
    UILabel *l=[UILabel new];l.numberOfLines=0;l.text=s;l.textColor=ink();
    l.font=[[UIFontMetrics defaultMetrics] scaledFontForFont:[UIFont systemFontOfSize:size weight:weight]];
    l.adjustsFontForContentSizeCategory=YES;return l;
}
- (void)head:(NSString *)k title:(NSString *)s{
    UILabel *ey=[self label:k.uppercaseString size:11 weight:UIFontWeightSemibold];ey.textColor=UIColor.darkGrayColor;
    [_stack addArrangedSubview:ey];UILabel *h=[self label:s size:33 weight:UIFontWeightBold];h.accessibilityTraits=UIAccessibilityTraitHeader;[_stack addArrangedSubview:h];
}
- (void)section:(NSString *)t{
    UILabel *h=[self label:t size:21 weight:UIFontWeightBold];h.accessibilityTraits=UIAccessibilityTraitHeader;[_stack addArrangedSubview:h];
}
- (void)body:(NSString *)s{if(s.length)[_stack addArrangedSubview:[self label:s size:16 weight:UIFontWeightRegular]];}
- (void)card:(NSString *)title text:(NSString *)text dark:(BOOL)dark{
    UIStackView *box=[UIStackView new];box.axis=UILayoutConstraintAxisVertical;box.spacing=6;
    box.layoutMargins=UIEdgeInsetsMake(17,17,17,17);box.layoutMarginsRelativeArrangement=YES;
    box.backgroundColor=dark?ink():UIColor.whiteColor;box.layer.cornerRadius=16;
    UILabel *a=[self label:title size:dark?23:17 weight:UIFontWeightSemibold];UILabel *b=[self label:text size:16 weight:UIFontWeightRegular];
    if(dark){a.textColor=UIColor.whiteColor;b.textColor=[UIColor colorWithWhite:.86 alpha:1];}
    [box addArrangedSubview:a];[box addArrangedSubview:b];[_stack addArrangedSubview:box];
}
- (UIButton *)button:(NSString *)t detail:(NSString *)detail symbol:(NSString *)symbol dark:(BOOL)dark action:(SFAction)block {
    UIButtonConfiguration *cfg=dark?[UIButtonConfiguration filledButtonConfiguration]:[UIButtonConfiguration grayButtonConfiguration];
    cfg.title=t;cfg.subtitle=detail;cfg.titleAlignment=UIButtonConfigurationTitleAlignmentLeading;
    cfg.baseForegroundColor=dark?UIColor.whiteColor:ink();cfg.baseBackgroundColor=dark?ink():UIColor.whiteColor;
    cfg.background.backgroundColor=dark?ink():UIColor.whiteColor;cfg.cornerStyle=UIButtonConfigurationCornerStyleMedium;
    cfg.titleLineBreakMode=NSLineBreakByWordWrapping;cfg.subtitleLineBreakMode=NSLineBreakByWordWrapping;cfg.titlePadding=4;
    cfg.contentInsets=NSDirectionalEdgeInsetsMake(13,15,13,15);
    if(symbol){cfg.image=[UIImage systemImageNamed:symbol];cfg.imagePadding=12;}
    __weak SFPage *weak=self;
    UIButton *b=[UIButton buttonWithConfiguration:cfg primaryAction:[UIAction actionWithHandler:^(__kindof UIAction *a){SFPage *p=weak;if(p)block(p);}]];
    b.contentHorizontalAlignment=UIControlContentHorizontalAlignmentLeading;[b.heightAnchor constraintGreaterThanOrEqualToConstant:48].active=YES;
    [_stack addArrangedSubview:b];return b;
}
- (void)push:(SFSicht)mode object:(NSDictionary *)obj{
    SFPage *p=[SFPage page:mode object:obj];p.hidesBottomBarWhenPushed=YES;
    [self.navigationController pushViewController:p animated:YES];
}
- (void)showAlert:(NSString *)title text:(NSString *)text{
    UIAlertController *a=[UIAlertController alertControllerWithTitle:title message:text preferredStyle:UIAlertControllerStyleAlert];
    [a addAction:[UIAlertAction actionWithTitle:@"Schließen" style:UIAlertActionStyleDefault handler:nil]];[self presentViewController:a animated:YES completion:nil];
}
- (void)render{
    for(UIView *v in [_stack.arrangedSubviews copy]){[_stack removeArrangedSubview:v];[v removeFromSuperview];}
    self.submitButton=nil;
    switch(_mode){
        case SFHeute:[self home];break;case SFPfad:[self path];break;case SFPruefung:[self exams];break;case SFStand:[self stats];break;
        case SFLektion:[self lesson];break;case SFFall:[self casePage];break;case SFRunde:[self quiz];break;case SFBericht:[self report];break;
        case SFLabor:[self lab];break;case SFQuellen:[self sources];break;
    }
}
- (void)moduleButton:(NSDictionary *)m{
    NSString *sub=[m[@"id"] intValue]==14?@"WiSo":[NSString stringWithFormat:@"LF %02d · %@",[m[@"id"] intValue],m[@"scope"]];
    [self button:m[@"title"] detail:sub symbol:@"book" dark:NO action:^(SFPage *p){[p push:SFLektion object:m];}];
}
- (void)resumeButton{
    if(self.kurs.session)[self button:@"Runde fortsetzen" detail:self.kurs.session[@"title"] symbol:@"play.fill" dark:YES action:^(SFPage *p){[p push:SFRunde object:nil];}];
}
- (void)home{
    self.navigationItem.title=@"Stromform";self.navigationItem.rightBarButtonItem=[[UIBarButtonItem alloc] initWithImage:[UIImage systemImageNamed:@"info.circle"] style:UIBarButtonItemStylePlain target:self action:@selector(openSources)];
    [self head:@"Energie- und Gebäudetechnik" title:@"Deine Werkstatt"];
    if(!self.kurs.modules.count){[self body:@"Der Kurs konnte nicht geladen werden."];return;}
    [self resumeButton];NSDictionary *focus=self.kurs.modules[4];
    [self card:@"Schutztechnik" text:@"Fehlerströme verstehen, Messwerte einordnen und das passende Schutzorgan begründen." dark:YES];
    [self button:@"Lektion öffnen" detail:@"Lernfeld 05" symbol:@"bolt.shield" dark:NO action:^(SFPage *p){[p push:SFLektion object:focus];}];
    [self section:@"Direkt üben"];
    [self button:@"Schaltungslabor" detail:@"Strom und Spannung selbst verändern" symbol:@"slider.horizontal.3" dark:NO action:^(SFPage *p){[p push:SFLabor object:nil];}];
    NSDictionary *c=self.kurs.cases.firstObject;
    if(c)[self button:@"Prüfung Teil 1" detail:c[@"title"] symbol:@"doc.text" dark:NO action:^(SFPage *p){[p push:SFFall object:c];}];
    [self section:@"Für dein zweites Lehrjahr"];for(NSNumber *i in @[@5,@6,@7])[self moduleButton:self.kurs.modules[i.integerValue]];
}
- (void)openSources{[self push:SFQuellen object:nil];}
- (void)path{
    self.navigationItem.title=@"Lernpfad";[self head:@"Ausbildungsplan NRW" title:@"Lernfelder"];
    NSArray *labels=@[@"Alle",@"1. J.",@"2. J.",@"3. J.",@"4. J.",@"WiSo"];
    UISegmentedControl *segments=[[UISegmentedControl alloc] initWithItems:labels];segments.selectedSegmentIndex=_filter;
    [segments addTarget:self action:@selector(filterChanged:) forControlEvents:UIControlEventValueChanged];[_stack addArrangedSubview:segments];
    for(NSDictionary *m in self.kurs.modules){NSInteger y=[m[@"year"] integerValue];if(!_filter||(_filter==5?y==0:y==_filter))[self moduleButton:m];}
}
- (void)filterChanged:(UISegmentedControl *)s{_filter=s.selectedSegmentIndex;[self render];}
- (void)lesson{
    NSDictionary *m=_object;self.navigationItem.title=@"Lektion";[self head:m[@"scope"] title:m[@"title"]];
    [self card:@"Das Prinzip" text:m[@"principle"] dark:YES];[self card:@"Aus der Praxis" text:m[@"example"] dark:NO];
    [self card:@"Darauf kommt es an" text:m[@"trap"] dark:NO];
    [self button:@"Übungen starten" detail:[NSString stringWithFormat:@"%lu Aufgaben",(unsigned long)[m[@"ids"] count]] symbol:@"play.fill" dark:YES action:^(SFPage *p){[p startTitle:m[@"title"] ids:m[@"ids"] exam:NO];}];
    [self button:@"Fachquellen" detail:nil symbol:@"books.vertical" dark:NO action:^(SFPage *p){[p push:SFQuellen object:@{@"ids":m[@"sources"]}];}];
}
- (void)exams{
    self.navigationItem.title=@"Prüfung";[self head:@"Gesellenprüfung" title:@"Falltraining"];[self resumeButton];
    for(NSDictionary *c in self.kurs.cases)[self button:c[@"title"] detail:[NSString stringWithFormat:@"Teil %@ · 7 Aufgaben",c[@"part"]] symbol:@"doc.text" dark:NO action:^(SFPage *p){[p push:SFFall object:c];}];
    [self card:@"Prüfungsrahmen" text:@"Teil 1 zählt 30 %. Teil 2 umfasst Kundenauftrag (36 %), Systementwurf (12 %), Funktions- und Systemanalyse (12 %) und WiSo (10 %). Die Übungsfälle trainieren die schriftliche Bearbeitung." dark:NO];
}
- (void)casePage{
    NSDictionary *c=_object;self.navigationItem.title=@"Kundenauftrag";[self head:[NSString stringWithFormat:@"Prüfung · Teil %@",c[@"part"]] title:c[@"title"]];
    [self card:@"Dein Auftrag" text:c[@"intro"] dark:NO];[self body:@"Sieben Aufgaben, ohne Zeitlimit. Alle Rechenwege erscheinen in der Auswertung."];
    [self button:@"Fall starten" detail:nil symbol:@"play.fill" dark:YES action:^(SFPage *p){[p startTitle:c[@"title"] ids:c[@"ids"] exam:YES];}];
}
- (void)startTitle:(NSString *)title ids:(NSArray *)ids exam:(BOOL)exam{
    if(!ids.count)return;
    void (^start)(void)=^{[self.kurs start:title ids:ids exam:exam];[self push:SFRunde object:nil];};
    if(!self.kurs.session){start();return;}
    UIAlertController *a=[UIAlertController alertControllerWithTitle:@"Runde wechseln?" message:self.kurs.session[@"title"] preferredStyle:UIAlertControllerStyleAlert];
    [a addAction:[UIAlertAction actionWithTitle:@"Fortsetzen" style:UIAlertActionStyleDefault handler:^(UIAlertAction *action){[self push:SFRunde object:nil];}]];
    [a addAction:[UIAlertAction actionWithTitle:@"Neue Runde starten" style:UIAlertActionStyleDestructive handler:^(UIAlertAction *action){start();}]];
    [a addAction:[UIAlertAction actionWithTitle:@"Abbrechen" style:UIAlertActionStyleCancel handler:nil]];[self presentViewController:a animated:YES completion:nil];
}
- (void)stats{
    self.navigationItem.title=@"Lernstand";[self head:@"Auf diesem Gerät" title:@"Dein Lernstand"];
    NSUInteger ok=0,attempt=0;for(NSDictionary *v in self.kurs.progress.allValues){ok+=[v[@"ok"] boolValue];attempt+=[v[@"attempts"] unsignedIntegerValue];}
    [self card:[NSString stringWithFormat:@"%lu zuletzt richtig",(unsigned long)ok] text:[NSString stringWithFormat:@"%lu abgegebene Antworten",(unsigned long)attempt] dark:YES];
    NSArray *errors=self.kurs.mistakes;
    if(errors.count)[self button:@"Fehler wiederholen" detail:[NSString stringWithFormat:@"%lu offene Aufgaben",(unsigned long)errors.count] symbol:@"arrow.counterclockwise" dark:NO action:^(SFPage *p){[p startTitle:@"Fehlertraining" ids:errors exam:NO];}];
    [self resumeButton];[self section:@"Abgeschlossene Runden"];
    if(!self.kurs.history.count)[self body:@"Hier erscheint deine erste Auswertung, sobald du eine Runde beendet hast."];
    for(NSDictionary *run in self.kurs.history){
        NSString *sub=[NSString stringWithFormat:@"%@ / %lu richtig · %@",run[@"score"],(unsigned long)[run[@"answers"] count],[NSDateFormatter localizedStringFromDate:run[@"date"] dateStyle:NSDateFormatterShortStyle timeStyle:NSDateFormatterShortStyle]];
        [self button:run[@"title"] detail:sub symbol:@"chart.bar" dark:NO action:^(SFPage *p){[p push:SFBericht object:run];}];
    }
}
- (void)sources{
    self.navigationItem.title=@"Quellen";[self head:@"Fachliche Grundlagen" title:@"Quellen"];
    NSArray *ids=_object[@"ids"]?:[self.kurs.sources.allKeys sortedArrayUsingSelector:@selector(compare:)];
    for(NSString *key in ids){NSArray *s=self.kurs.sources[key];if(s.count!=3)continue;
        [self button:s[0] detail:s[1] symbol:@"arrow.up.right" dark:NO action:^(SFPage *p){NSURL *url=[NSURL URLWithString:s[2]];if(url)[UIApplication.sharedApplication openURL:url options:@{} completionHandler:nil];}];
    }
}
- (void)showMaterial:(NSDictionary *)q{
    if(q[@"figure"]){
        SFDiagramm *v=[SFDiagramm new];v.contacts=[q[@"figure"] isEqual:@"contacts"];v.r1=20;v.r2=40;v.volts=24;
        v.backgroundColor=UIColor.whiteColor;v.layer.cornerRadius=14;v.isAccessibilityElement=YES;
        v.accessibilityLabel=v.contacts?@"Zwei Kontakte in Reihe mit H1. S1 offen, S2 geschlossen.":@"20 und 40 Ohm in Reihe an einer 24-Volt-Quelle.";
        [v.heightAnchor constraintEqualToConstant:126].active=YES;[_stack addArrangedSubview:v];
    }
    NSArray *rows=q[@"reading"];
    if(rows.count>1){
        NSArray *headers=rows.firstObject;NSMutableArray *lines=[NSMutableArray array];
        for(NSUInteger i=1;i<rows.count;i++){
            NSArray *row=rows[i];NSMutableArray *parts=[NSMutableArray array];
            for(NSUInteger j=1;j<MIN(row.count,headers.count);j++)[parts addObject:[NSString stringWithFormat:@"%@: %@",headers[j],row[j]]];
            [lines addObject:[NSString stringWithFormat:@"%@  ·  %@",row.firstObject,[parts componentsJoinedByString:@", "]]];
        }
        [self card:@"Mess- und Prüfdaten" text:[lines componentsJoinedByString:@"\n"] dark:NO];
    }
}
- (void)quiz{
    NSDictionary *s=self.kurs.session,*q=self.kurs.question;
    if(!q){self.navigationItem.title=@"Lernrunde";[self body:@"Die Runde ist abgeschlossen."];return;}
    self.navigationItem.title=s[@"title"];
    BOOL graded=[s[@"graded"] boolValue];NSUInteger index=[s[@"index"] unsignedIntegerValue],total=[s[@"ids"] count];
    NSDictionary *ctx=[self.kurs context:q[@"id"]];
    if(ctx)[self button:@"Auftrag nachlesen" detail:ctx[@"title"] symbol:@"doc.plaintext" dark:NO action:^(SFPage *p){[p showAlert:ctx[@"title"] text:ctx[@"intro"]];}];
    UIProgressView *bar=[[UIProgressView alloc] initWithProgressViewStyle:UIProgressViewStyleDefault];bar.progressTintColor=ink();
    bar.progress=(index+1)/(float)total;[_stack addArrangedSubview:bar];
    [self head:[NSString stringWithFormat:@"Aufgabe %lu von %lu",(unsigned long)index+1,(unsigned long)total] title:q[@"prompt"]];[self showMaterial:q];
    NSString *type=q[@"type"];id draft=s[@"draft"];
    if([type isEqual:@"calc"]){
        NSString *unit=q[@"unit"];UITextField *f=[UITextField new];f.borderStyle=UITextBorderStyleRoundedRect;f.backgroundColor=UIColor.whiteColor;
        f.keyboardType=UIKeyboardTypeDecimalPad;f.placeholder=unit.length?[NSString stringWithFormat:@"Ergebnis in %@",unit]:@"Dein Ergebnis";
        f.accessibilityLabel=f.placeholder;f.text=draft;f.enabled=!graded;f.delegate=self;
        [f addTarget:self action:@selector(numberChanged:) forControlEvents:UIControlEventEditingChanged];
        UIToolbar *accessory=[UIToolbar new];[accessory sizeToFit];
        accessory.items=@[[[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemFlexibleSpace target:nil action:nil],[[UIBarButtonItem alloc] initWithTitle:@"Fertig" style:UIBarButtonItemStyleDone target:self action:@selector(closeKeyboard)]];
        f.inputAccessoryView=accessory;[f.heightAnchor constraintGreaterThanOrEqualToConstant:50].active=YES;[_stack addArrangedSubview:f];
        if(graded&&unit.length)[self body:unit];
    }else{
        BOOL order=[type isEqual:@"order"];if(order)[self body:@"Tippe die Schritte der Reihe nach an. Erneutes Antippen entfernt einen Schritt."];
        for(NSString *option in s[@"options"][q[@"id"]]){
            NSArray *sequence=order&&[draft isKindOfClass:NSArray.class]?draft:@[];
            NSUInteger pos=[sequence indexOfObject:option];BOOL picked=order?(pos!=NSNotFound):[draft isEqual:option];
            NSString *t=(order&&picked)?[NSString stringWithFormat:@"%lu. %@",(unsigned long)(pos+1),option]:option;
            UIButton *b=[self button:t detail:nil symbol:picked?@"checkmark.circle.fill":@"circle" dark:picked action:^(SFPage *p){
                if(order){
                    NSMutableArray *answers=[sequence mutableCopy];if(picked)[answers removeObject:option];else[answers addObject:option];
                    [p.kurs setDraft:answers];
                }else [p.kurs setDraft:option];
                [p render];
            }];
            if(graded)b.userInteractionEnabled=NO;
            if(picked)b.accessibilityTraits|=UIAccessibilityTraitSelected;
        }
    }
    if(graded){NSDictionary *r=[s[@"answers"] lastObject];[self feedback:r question:q];}
    NSString *action=graded?(index+1==total?@"Auswertung öffnen":@"Weiter"):([s[@"exam"] boolValue]?@"Antwort abgeben":@"Antwort prüfen");
    self.submitButton=[self button:action detail:nil symbol:@"arrow.right" dark:YES action:^(SFPage *p){
        [p closeKeyboard];if(graded)[p.kurs advance];else[p.kurs submit];
        if(!p.kurs.session){p.mode=SFBericht;p.object=p.kurs.history.firstObject;[p render];[p.scroll setContentOffset:CGPointZero animated:NO];}
        else {BOOL feedback=[p.kurs.session[@"graded"] boolValue];[p render];[p.view layoutIfNeeded];
            if(feedback)[p.scroll scrollRectToVisible:[p.submitButton convertRect:p.submitButton.bounds toView:p.scroll] animated:YES];
            else [p.scroll setContentOffset:CGPointZero animated:NO];}
    }];
    self.submitButton.enabled=graded||self.kurs.canSubmit;
}
- (void)feedback:(NSDictionary *)r question:(NSDictionary *)q{
    BOOL ok=[r[@"ok"] boolValue];NSString *answer=valueText(q[@"answer"],q);
    NSString *text=[NSString stringWithFormat:@"Deine Antwort: %@\n%@\n%@",valueText(r[@"value"],q),ok?@"":[NSString stringWithFormat:@"Lösung: %@\n",answer],q[@"why"]];
    [self card:ok?@"Richtig gelöst":@"Noch einmal ansehen" text:text dark:NO];
}
- (void)numberChanged:(UITextField *)sender{[self.kurs setDraft:sender.text?:@""];self.submitButton.enabled=self.kurs.canSubmit;}
- (void)closeKeyboard{[self.view endEditing:YES];}
- (BOOL)textFieldShouldReturn:(UITextField *)textField{[textField resignFirstResponder];return YES;}
- (void)report{
    NSDictionary *run=_object;NSArray *results=run[@"answers"];self.navigationItem.title=@"Auswertung";
    [self head:@"Abgeschlossene Runde" title:run[@"title"]];
    [self card:[NSString stringWithFormat:@"%@ / %lu richtig",run[@"score"],(unsigned long)results.count] text:@"Öffne eine Aufgabe für die Lösung und den Rechenweg." dark:YES];
    NSMutableArray *errors=[NSMutableArray array];for(NSDictionary *r in results)if(![r[@"ok"] boolValue])[errors addObject:r[@"id"]];
    if(errors.count)[self button:@"Fehler dieser Runde üben" detail:nil symbol:@"arrow.counterclockwise" dark:NO action:^(SFPage *p){[p startTitle:@"Fehlertraining" ids:errors exam:NO];}];
    for(NSDictionary *r in results){NSDictionary *q=self.kurs.questions[r[@"id"]];BOOL ok=[r[@"ok"] boolValue];
        [self button:q[@"prompt"] detail:ok?@"Richtig":@"Wiederholen" symbol:ok?@"checkmark.circle":@"arrow.counterclockwise.circle" dark:NO action:^(SFPage *p){
            NSDictionary *c=[p.kurs context:q[@"id"]];NSString *intro=c?[c[@"intro"] stringByAppendingString:@"\n\n"]:@"";
            NSString *text=[NSString stringWithFormat:@"%@Deine Antwort: %@\nLösung: %@\n\n%@",intro,valueText(r[@"value"],q),valueText(q[@"answer"],q),q[@"why"]];
            [p showAlert:q[@"prompt"] text:text];
        }];
    }
}
- (void)lab{
    self.navigationItem.title=@"Schaltungslabor";[self head:@"Interaktives Modell" title:@"Reihenschaltung"];
    [self body:@"Verändere die Quelle oder einen Widerstand. Die beiden Teilspannungen ergeben zusammen die Quellenspannung."];
    self.diagram=[SFDiagramm new];self.diagram.backgroundColor=UIColor.whiteColor;self.diagram.layer.cornerRadius=14;
    [self.diagram.heightAnchor constraintEqualToConstant:136].active=YES;[_stack addArrangedSubview:self.diagram];self.labLabels=[NSMutableArray array];
    NSArray *values=@[@(_volts),@(_r1),@(_r2)],*names=@[@"Quelle",@"R₁",@"R₂"];
    for(NSInteger i=0;i<3;i++){UILabel *l=[self label:@"" size:16 weight:UIFontWeightSemibold];[_labLabels addObject:l];[_stack addArrangedSubview:l];
        UISlider *slider=[UISlider new];slider.minimumValue=i?5:3;slider.maximumValue=i?100:48;slider.value=[values[i] floatValue];slider.tag=i;
        slider.minimumTrackTintColor=ink();slider.accessibilityLabel=names[i];[slider addTarget:self action:@selector(slid:) forControlEvents:UIControlEventValueChanged];[_stack addArrangedSubview:slider];}
    self.labResult=[self label:@"" size:20 weight:UIFontWeightSemibold];[_stack addArrangedSubview:_labResult];[self updateLab];
}
- (void)slid:(UISlider *)slider{
    if(slider.tag==0)_volts=round(slider.value);else if(slider.tag==1)_r1=5*round(slider.value/5);else _r2=5*round(slider.value/5);
    slider.value=slider.tag==0?_volts:(slider.tag==1?_r1:_r2);[self updateLab];
}
- (void)updateLab{
    self.diagram.r1=_r1;self.diagram.r2=_r2;self.diagram.volts=_volts;[self.diagram setNeedsDisplay];
    self.labLabels[0].text=[NSString stringWithFormat:@"Quelle   %.0f V",_volts];self.labLabels[1].text=[NSString stringWithFormat:@"R₁   %.0f Ω",_r1];self.labLabels[2].text=[NSString stringWithFormat:@"R₂   %.0f Ω",_r2];
    double i=_volts/(_r1+_r2);self.labResult.text=[NSString stringWithFormat:@"Strom   %@ mA\nU₁   %@ V     U₂   %@ V",fmtNum(i*1000),fmtNum(i*_r1),fmtNum(i*_r2)];
}
@end

@interface SFAppDelegate:UIResponder<UIApplicationDelegate>
@property(nonatomic,strong) UIWindow *window;
@end
@implementation SFAppDelegate
- (BOOL)application:(UIApplication *)application didFinishLaunchingWithOptions:(NSDictionary *)options{
    self.window=[[UIWindow alloc] initWithFrame:UIScreen.mainScreen.bounds];
    UITabBarController *tabs=[UITabBarController new];tabs.view.tintColor=ink();tabs.tabBar.tintColor=ink();
    UITabBarAppearance *appearance=[UITabBarAppearance new];[appearance configureWithOpaqueBackground];appearance.backgroundColor=paper();tabs.tabBar.standardAppearance=appearance;tabs.tabBar.scrollEdgeAppearance=appearance;
    NSArray *titles=@[@"Heute",@"Lernpfad",@"Prüfung",@"Lernstand"],*icons=@[@"house",@"book",@"doc.text",@"chart.bar"];
    NSMutableArray *controllers=[NSMutableArray array];
    for(NSInteger i=0;i<4;i++){SFPage *page=[SFPage page:(SFSicht)i object:nil];UINavigationController *n=[[UINavigationController alloc] initWithRootViewController:page];
        n.tabBarItem=[[UITabBarItem alloc] initWithTitle:titles[i] image:[UIImage systemImageNamed:icons[i]] tag:i];n.navigationBar.tintColor=ink();[controllers addObject:n];}
    tabs.viewControllers=controllers;self.window.rootViewController=tabs;[self.window makeKeyAndVisible];return YES;
}
@end
int main(int argc,char **argv){@autoreleasepool{return UIApplicationMain(argc,argv,nil,NSStringFromClass(SFAppDelegate.class));}}
