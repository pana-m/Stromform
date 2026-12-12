- (NSArray *)entries{
    static NSArray *all;
    static dispatch_once_t once;
    dispatch_once(&once,^{
        NSURL *url=[NSBundle.mainBundle URLForResource:@"Kurs" withExtension:@"json"];
        NSDictionary *data=[NSJSONSerialization JSONObjectWithData:[NSData dataWithContentsOfURL:url] options:0 error:NULL];
        NSMutableArray *items=[data[@"atlas"] mutableCopy];
        for(NSDictionary *lesson in [data[@"basics"] arrayByAddingObjectsFromArray:data[@"catalog"]]){
            NSMutableDictionary *item=[lesson mutableCopy];
            item[@"group"]=lesson[@"basic"]?@"Grundlagen Elektrotechnik":lesson[@"parent"]?@"Fachwissen":@"Lernfelder & WiSo";
            [items addObject:item];
        }
        all=[items copy];
    });
    return all;
}
- (UIImageView *)illustration:(UIImage *)image{
    UIImageView *picture=[[UIImageView alloc]initWithImage:image];
    picture.contentMode=UIViewContentModeScaleAspectFit;
    picture.layer.cornerRadius=18;
    picture.clipsToBounds=YES;
    [picture setContentCompressionResistancePriority:UILayoutPriorityDefaultLow forAxis:UILayoutConstraintAxisHorizontal];
    [picture.heightAnchor constraintEqualToAnchor:picture.widthAnchor multiplier:image.size.height/image.size.width].active=YES;
    [_stack addArrangedSubview:picture];
    return picture;
}
- (void)home{
    self.navigationItem.title=@"Stromform";
    [self head:nil title:@"Werkstatt"];
    [self illustration:planImage(2,_power)];
    __weak SFPage *weak=self;
    UISwitch *toggle=[UISwitch new];
    toggle.onTintColor=ink();toggle.on=_power;
    toggle.accessibilityLabel=@"Schalter S1";
    [toggle addAction:[UIAction actionWithHandler:^(UIAction *action){
        weak.power=!weak.power;[weak render];
    }] forControlEvents:UIControlEventValueChanged];
    UILabel *label=[self label:_power?@"S1 zu · K1 zieht an · Licht an":@"S1 offen · Licht aus" size:16 weight:UIFontWeightMedium];
    UIStackView *row=[[UIStackView alloc]initWithArrangedSubviews:@[label,toggle]];
    row.alignment=UIStackViewAlignmentCenter;
    [_stack addArrangedSubview:row];
    [self button:@"Schaltung bauen" detail:@"Verbinde die Anschlüsse und teste dein Licht." symbol:@"point.3.connected.trianglepath.dotted" dark:YES action:^(SFPage *p){[p push:SFBuild object:nil];}].accessibilityIdentifier=@"build";
    [self button:@"Vier Pläne vergleichen" detail:@"Eine Flurbeleuchtung aus vier Blickwinkeln" symbol:@"square.on.square" dark:NO action:^(SFPage *p){
        [p push:SFPlans object:[p entries][0]];
    }].accessibilityIdentifier=@"plans";
    [self button:@"Schaltzeichen erkennen" detail:@"Fünf Bilder pro Runde" symbol:@"rectangle.on.rectangle" dark:NO action:^(SFPage *p){[p push:SFMatch object:nil];}];
    [self toolsRow];
    [self button:@"Widerstandslabor" detail:@"Spannung und Widerstände verändern" symbol:@"slider.horizontal.3" dark:NO action:^(SFPage *p){[p push:SFLabor object:nil];}];
}
- (void)training{
    [self head:nil title:@"Training"];
    [self resumeButton];
    [self button:@"Grundlagen Elektrotechnik" detail:@"Strom, Spannung, Leistung und Schaltungen" symbol:@"bolt" dark:YES action:^(SFPage *p){[p push:SFBasis object:nil];}].accessibilityIdentifier=@"Grundkurs";
    [self button:@"Zeichenquiz" detail:nil symbol:@"puzzlepiece" dark:NO action:^(SFPage *p){[p push:SFMatch object:nil];}];
    [self button:@"Fachthemen" detail:@"Nach Ausbildungsjahr" symbol:@"books.vertical" dark:NO action:^(SFPage *p){[p push:SFPfad object:nil];}];
    [self button:@"Prüfung & Praxisfälle" detail:nil symbol:@"doc.text" dark:NO action:^(SFPage *p){[p push:SFPruefung object:nil];}];
    [self button:@"Lernstand" detail:nil symbol:@"chart.bar" dark:NO action:^(SFPage *p){[p push:SFStand object:nil];}];
    [self toolsRow];
    [self button:@"Quellen" detail:nil symbol:@"link" dark:NO action:^(SFPage *p){[p openSources];}];
}
- (void)plans{
    self.navigationItem.title=@"Flurbeleuchtung";
    if(!_planReady){_planReady=YES;_planIndex=[_object[@"plan"] integerValue];}
    UISegmentedControl *picker=[[UISegmentedControl alloc]initWithItems:@[@"Übersicht",@"Zusammen",@"Aufgelöst",@"Grundriss"]];
    picker.selectedSegmentIndex=_planIndex;
    __weak SFPage *weak=self;
    [picker addAction:[UIAction actionWithHandler:^(UIAction *action){
        weak.planIndex=[(UISegmentedControl *)action.sender selectedSegmentIndex];[weak render];
    }] forControlEvents:UIControlEventValueChanged];
    [_stack addArrangedSubview:picker];
    NSDictionary *entry=[self entries][_planIndex];
    [self illustration:planImage(_planIndex,_power)];
    [self button:_power?@"S1 öffnen":@"S1 schließen" detail:_power?@"K1 angezogen · E1 leuchtet":@"K1 abgefallen · E1 aus" symbol:_power?@"lightbulb.fill":@"lightbulb" dark:YES action:^(SFPage *p){p.power=!p.power;[p render];}].accessibilityIdentifier=@"plan.toggle";
    [self section:entry[@"title"]];
    [self body:entry[@"principle"]];
    [self card:@"So liest du den Plan" text:entry[@"example"] dark:NO];
    [self body:@"Vereinfachte Lehrbilder. S1 ist der Schalter, K1 das Relais und E1 die Leuchte."];
}
- (void)lexicon{
    self.navigationItem.title=@"Lexikon";
    self.navigationItem.rightBarButtonItem=[[UIBarButtonItem alloc]initWithImage:[UIImage systemImageNamed:@"info.circle"] style:UIBarButtonItemStylePlain target:self action:@selector(openSources)];
    UISearchBar *search=[UISearchBar new];
    search.placeholder=@"Begriff, Kürzel oder Formel";search.searchBarStyle=UISearchBarStyleMinimal;search.delegate=self;search.text=_query;
    [_stack addArrangedSubview:search];
    _list=[UIStackView new];_list.axis=UILayoutConstraintAxisVertical;_list.spacing=7;
    [_stack addArrangedSubview:_list];
    [self catalog:_query];
}
- (void)catalog:(NSString *)query{
    self.query=query;
    for(UIView *v in [_list.arrangedSubviews copy])[v removeFromSuperview];
    UIStackView *outer=_stack;_stack=_list;
    NSArray *icons=@[@"map",@"scribble",@"lightbulb",@"shield",@"house",@"network",@"bolt",@"books.vertical",@"function"];
    NSMutableOrderedSet *groups=[NSMutableOrderedSet orderedSet];
    for(NSDictionary *item in self.entries)[groups addObject:item[@"group"]];
    if(!query.length && !_object){
        for(NSUInteger i=0;i<groups.count;i++){
            NSString *name=groups[i];
            [self button:name detail:nil symbol:icons[i%icons.count] dark:i==0 action:^(SFPage *p){
                [p push:SFLex object:@{@"group":name}];
            }];
        }
    }else{
        NSString *group=_object[@"group"];
        if(group)[self section:group];
        NSUInteger count=0;
        for(NSDictionary *entry in self.entries){
            if(group&&![entry[@"group"] isEqual:group])continue;
            NSString *haystack=[NSString stringWithFormat:@"%@ %@ %@ %@ %@",entry[@"title"],entry[@"scope"]?:@"",entry[@"principle"],entry[@"example"],entry[@"group"]];
            if(query.length&&![haystack localizedStandardContainsString:query])continue;
            count++;
            UIButton *row=[self button:entry[@"title"] detail:group?nil:entry[@"group"] symbol:entry[@"symbol"]?:@"arrow.up.right" dark:NO action:^(SFPage *p){
                [p push:entry[@"plan"]?SFPlans:SFArticle object:entry];
            }];
            if(entry[@"glyph"]){
                UIButtonConfiguration *cfg=row.configuration;
                cfg.image=[self symbolImage:[entry[@"glyph"] intValue] small:YES];row.configuration=cfg;
            }
        }
        if(!count)[self body:@"Kein Treffer. Versuche ein kürzeres Stichwort."];
    }
    _stack=outer;
}
- (UIImage *)symbolImage:(NSInteger)i small:(BOOL)small{
    CGSize size=small?CGSizeMake(62,42):CGSizeMake(320,148);
    return sheet(size,^(CGContextRef c){
        CGContextTranslateCTM(c,size.width/2,size.height/2);
        CGFloat scale=small?.66:2.1;CGContextScaleCTM(c,scale,scale);glyph(i);
    });
}
- (void)hallway:(BOOL)cross{
    BOOL left=_positions&1,right=_positions&2,middle=_positions&4;
    BOOL lit=(left==right)!=middle;
    UIImage *drawing=sheet(CGSizeMake(320,180),^(CGContextRef c){
        mark(@"12 V",8,35);
        wire(10,82,52,82);ring(54,82,2);
        wire(54,82,92,left?112:52);
        wire(228,right?112:52,266,82);ring(266,82,2);
        wire(268,82,294,82);wire(294,82,294,110);
        bulb(294,123,lit);wire(294,136,294,158);wire(294,158,10,158);mark(@"0 V",9,136);
        for(int i=0;i<2;i++){
            int y=i?112:52;
            ring(92,y,2);ring(228,y,2);
            wire(94,y,132,y);wire(188,y,226,y);
            wire(132,y,188,middle?164-y:y);
        }
        mark(@"S1",49,18);mark(cross?@"S3":@"S2",255,18);
        if(cross){mark(@"S2",152,18);box(132,40,56,84);}
        mark(lit?@"E1 an":@"E1 aus",141,133);
    });
    [self illustration:drawing];
    UIStackView *keys=[UIStackView new];keys.distribution=UIStackViewDistributionFillEqually;keys.spacing=8;
    for(int i=0;i<(cross?3:2);i++){
        int bit=i==0?1:cross&&i==1?4:2;
        UIButton *key=[self button:[NSString stringWithFormat:@"S%d",i+1] detail:nil symbol:@"arrow.up.arrow.down" dark:YES action:^(SFPage *p){
            p.positions^=bit;[p render];
        }];
        [key removeFromSuperview];[keys addArrangedSubview:key];
    }
    [_stack addArrangedSubview:keys];
}

- (void)article{
    NSDictionary *item=self.object;
    [self head:item[@"group"] title:item[@"title"]];
    if([item[@"title"] isEqual:@"Wechselschaltung"]||[item[@"title"] isEqual:@"Kreuzschaltung"]){
        [self hallway:[item[@"title"] isEqual:@"Kreuzschaltung"]];
    }
    if(item[@"glyph"])[self illustration:[self symbolImage:[item[@"glyph"] intValue] small:NO]];
    if(item[@"formula"])[self card:item[@"formula"] text:nil dark:YES];
    [self body:item[@"principle"]];
    [self figure:[item[@"id"] integerValue]];
    [self card:@"Beispiel" text:item[@"example"] dark:NO];
    [self body:item[@"trap"]];
    if(item[@"ids"])[self button:@"Aufgaben dazu" detail:nil symbol:@"play" dark:YES action:^(SFPage *p){[p startTitle:item[@"title"] ids:item[@"ids"] exam:NO];}];
    if(item[@"glyph"])[self button:@"Zeichenquiz" detail:nil symbol:@"play" dark:YES action:^(SFPage *p){[p push:SFMatch object:nil];}];
    if([item[@"group"] isEqual:@"Licht & Steuerung"]||item[@"glyph"])[self button:@"Schaltwerkstatt" detail:nil symbol:@"bolt" dark:NO action:^(SFPage *p){[p push:SFBuild object:nil];}];
}
- (void)match{
    self.navigationItem.title=@"Zeichenquiz";
    if(_round==5){
        [self head:nil title:[NSString stringWithFormat:@"%ld von 5 richtig",(long)_points]];
        [self button:@"Noch eine Runde" detail:nil symbol:@"arrow.clockwise" dark:YES action:^(SFPage *p){p.round=0;p.points=0;p.deck=nil;[p render];}];return;
    }
    if(!_deck){
        NSMutableArray *deck=[NSMutableArray array];
        for(NSDictionary *entry in self.entries)if(entry[@"glyph"])[deck insertObject:entry atIndex:arc4random_uniform((uint32_t)deck.count+1)];
        self.deck=deck;
    }
    NSDictionary *correct=_deck[_round];
    [self head:[NSString stringWithFormat:@"%ld / 5",(long)_round+1] title:@"Was siehst du?"];
    [self illustration:[self symbolImage:[correct[@"glyph"] intValue] small:NO]];
    if(_guess){
        [self card:[NSString stringWithFormat:@"%@ · %@",[_guess isEqual:correct]?@"Richtig":@"Gesucht",correct[@"title"]] text:correct[@"principle"] dark:NO];
        [self button:_round==4?@"Auswerten":@"Weiter" detail:nil symbol:@"arrow.right" dark:YES action:^(SFPage *p){p.round++;p.guess=nil;[p render];}];return;
    }
    NSMutableArray *choices=[NSMutableArray arrayWithObjects:_deck[_round+5],_deck[_round+10],nil];
    [choices insertObject:correct atIndex:arc4random_uniform(3)];
    for(NSDictionary *choice in choices)[self button:choice[@"title"] detail:nil symbol:nil dark:NO action:^(SFPage *p){
        if(p.guess)return;
        p.guess=choice;if([choice isEqual:correct])p.points++;[p render];
    }];
}
- (void)build{
    self.navigationItem.title=@"Schaltung bauen";
    NSArray *names=@[@"Einfach",@"UND",@"ODER",@"Frei"];
    NSArray *tasks=@[@"E1 soll genau dann leuchten, wenn S1 geschlossen ist. S2 bleibt ohne Wirkung.",@"E1 leuchtet nur, wenn beide Schalter geschlossen sind.",@"E1 leuchtet, sobald mindestens ein Schalter geschlossen ist.",@"Probiere eigene Verbindungen mit zwei Schaltern und einer Lampe aus."];
    UISegmentedControl *selector=[[UISegmentedControl alloc]initWithItems:names];
    selector.selectedSegmentIndex=_level;
    __weak SFPage *weak=self;
    [selector addAction:[UIAction actionWithHandler:^(UIAction *a){
        weak.level=[(UISegmentedControl *)a.sender selectedSegmentIndex];[weak render];
    }] forControlEvents:UIControlEventValueChanged];
    [_stack addArrangedSubview:selector];
    [self body:tasks[_level]];
    SFBoard *board=[SFBoard new];board.goal=[@[@10,@8,@14,@0][_level] intValue];
    [board.heightAnchor constraintEqualToAnchor:board.widthAnchor multiplier:.75].active=YES;
    [_stack addArrangedSubview:board];
    UIStackView *switches=[UIStackView new];switches.spacing=8;switches.distribution=UIStackViewDistributionFillEqually;
    for(int i=0;i<2;i++){
        UIButton *key=[UIButton buttonWithConfiguration:[UIButtonConfiguration grayButtonConfiguration] primaryAction:[UIAction actionWithHandler:^(UIAction *a){
            board.state^=1<<i;[board refresh];
        }]];
        [key setTitle:i?@"S2 schalten":@"S1 schalten" forState:UIControlStateNormal];
        [key.heightAnchor constraintGreaterThanOrEqualToConstant:44].active=YES;
        [switches addArrangedSubview:key];
    }
    [_stack addArrangedSubview:switches];
    board.feedback=[self label:@"" size:16 weight:UIFontWeightMedium];board.feedback.accessibilityIdentifier=@"board.status";
    [_stack addArrangedSubview:board.feedback];[board refresh];
    if(_level<3){
        [self button:@"Schaltung prüfen" detail:nil symbol:@"checkmark" dark:YES action:^(SFPage *p){[board verify];}].accessibilityIdentifier=@"verify";
        UIButton *next=[self button:_level==2?@"Frei bauen":@"Nächste Aufgabe" detail:nil symbol:@"arrow.right" dark:NO action:^(SFPage *p){p.level++;[p render];}];
        next.hidden=YES;
        board.won=^{next.hidden=NO;};
    }
    [self body:@"Tippe zwei Kreise an, um eine Leitung zu legen. Dasselbe Paar entfernt sie. Kreuzungen sind getrennt."];
    [self button:@"Letzte Leitung zurück" detail:nil symbol:@"arrow.uturn.backward" dark:NO action:^(SFPage *p){[board.links removeLastObject];board.selected=-1;[board refresh];}];
    [self button:@"Neu beginnen" detail:nil symbol:@"arrow.clockwise" dark:NO action:^(SFPage *p){[p render];}];
    if(_level<3)[self button:@"Hinweis" detail:nil symbol:@"lightbulb" dark:NO action:^(SFPage *p){
        [p showAlert:@"Denk an den Rückweg" text:@[@"Verbinde Plus mit S1, die andere Seite von S1 mit E1 und den zweiten Lampenanschluss mit Minus.",@"Setze beide Kontakte hintereinander in einen einzigen Weg von Plus über E1 nach Minus.",@"Beide Schalter brauchen denselben Startpunkt und denselben Endpunkt. Die Lampe liegt im gemeinsamen Teil."][p.level]];
    }];
}
