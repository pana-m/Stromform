#import "Werkzeuge.h"
#import <SceneKit/SceneKit.h>
#import <math.h>

static NSArray *modelNames(void){return @[@"Widerstand",@"Spule",@"Kondensator",@"Transformator"];}
static NSArray *partsFor(NSInteger n){
    return @[
        @[@[@"Keramikkörper",@"Er trägt die Wicklung und isoliert sie elektrisch."],@[@"Widerstandsdraht",@"Im langen, dünnen Draht wird elektrische Energie in Wärme umgewandelt."],@[@"Anschlüsse",@"Über diese beiden Enden wird der Drahtwiderstand in einen Stromkreis eingebunden."]],
        @[@[@"Wicklung",@"Die isolierten Windungen erzeugen gemeinsam ein Magnetfeld, wenn Strom fließt."],@[@"Eisenkern",@"Der Kern bündelt den magnetischen Fluss und erhöht die Induktivität gegenüber einer vergleichbaren Luftspule."]],
        @[@[@"Erste Platte",@"Diese leitfähige Fläche bildet eine Elektrode."],@[@"Dielektrikum",@"Der Isolierstoff trennt die Elektroden. Zwischen den Platten kann sich ein elektrisches Feld aufbauen."],@[@"Zweite Platte",@"Bei einem geladenen idealen Kondensator trägt sie eine gleich große, entgegengesetzte Ladung."]],
        @[@[@"Primärwicklung",@"Eine Wechselspannung an der Primärwicklung erzeugt im Kern einen zeitlich veränderlichen magnetischen Fluss."],@[@"Eisenkern",@"Der geschlossene magnetische Pfad koppelt die beiden Wicklungen."],@[@"Sekundärwicklung",@"Der veränderliche Fluss induziert eine Spannung. Im idealen Modell bestimmt das Windungsverhältnis das Spannungsverhältnis."]]
    ][n];
}
static SCNVector3 xyz(float x,float y,float z){return SCNVector3Make(x,y,z);}
static SCNNode *piece(SCNNode *parent,SCNGeometry *g,SCNVector3 pos){
    SCNNode *node=[SCNNode nodeWithGeometry:g];node.position=pos;[parent addChildNode:node];return node;
}
static void rod(SCNNode *group,SCNVector3 a,SCNVector3 b,CGFloat radius){
    double dx=b.x-a.x,dy=b.y-a.y,dz=b.z-a.z,len=sqrt(dx*dx+dy*dy+dz*dz);
    SCNCylinder *g=[SCNCylinder cylinderWithRadius:radius height:len];g.radialSegmentCount=14;
    SCNNode *node=piece(group,g,xyz((a.x+b.x)/2,(a.y+b.y)/2,(a.z+b.z)/2));
    double side=hypot(dx,dz);
    if(side>.00001)node.rotation=SCNVector4Make(dz/side,0,-dx/side,acos(fmax(-1,fmin(1,dy/len))));
    else if(dy<0)node.eulerAngles=xyz(M_PI,0,0);
}
static void box(SCNNode *g,float x,float y,float z,float w,float h,float d){
    piece(g,[SCNBox boxWithWidth:w height:h length:d chamferRadius:.035],xyz(x,y,z));
}
// Sweep a continuous tube along a helix around the y-axis.
static void winding(SCNNode *g,float cx,float radius,float height,int turns,float tube){
    int steps=turns*26,sides=10;
    NSMutableData *verts=[NSMutableData data],*norms=[NSMutableData data],*faces=[NSMutableData data];
    float slope=height/(2*M_PI*turns);
    float scale=hypot(radius,slope);
    for(int i=0;i<=steps;i++){
        float t=2*M_PI*turns*i/steps,ct=cos(t),st=sin(t),y=-height/2+height*i/steps;
        for(int k=0;k<sides;k++){
            float u=2*M_PI*k/sides,cu=cos(u),su=sin(u);
            SCNVector3 normal=xyz(ct*cu+st*slope/scale*su,radius/scale*su,st*cu-ct*slope/scale*su);
            SCNVector3 pt=xyz(cx+radius*ct+tube*normal.x,y+tube*normal.y,radius*st+tube*normal.z);
            [verts appendBytes:&pt length:sizeof(pt)];[norms appendBytes:&normal length:sizeof(normal)];
            if(i<steps){uint16_t a=i*sides+k,b=i*sides+(k+1)%sides,c=a+sides,d=b+sides;
                uint16_t indices[]={a,b,c,b,d,c};[faces appendBytes:indices length:sizeof(indices)];}
        }
    }
    NSUInteger count=(steps+1)*sides;
    SCNGeometrySource *positions=[SCNGeometrySource geometrySourceWithVertices:verts.bytes count:count];
    SCNGeometrySource *normals=[SCNGeometrySource geometrySourceWithNormals:norms.bytes count:count];
    SCNGeometryElement *triangles=[SCNGeometryElement geometryElementWithData:faces primitiveType:SCNGeometryPrimitiveTypeTriangles primitiveCount:steps*sides*2 bytesPerIndex:2];
    piece(g,[SCNGeometry geometryWithSources:@[positions,normals] elements:@[triangles]],xyz(0,0,0));
    rod(g,xyz(cx+radius,-height/2,0),xyz(cx+radius,-height/2-.15,.6),tube);
    rod(g,xyz(cx+radius,height/2,0),xyz(cx+radius,height/2+.15,.6),tube);
}
@implementation SFModels {
    SCNView *_viewer; SCNNode *_camera;
    NSMutableArray<SCNNode*> *_groups;
    UIButton *_selector,*_part;
    UILabel *_detail;
    NSInteger _model,_selected;
}
- (void)viewDidLoad{
    [super viewDidLoad];self.title=@"3D-Modelle";self.view.backgroundColor=UIColor.systemBackgroundColor;
    self.navigationItem.rightBarButtonItem=[[UIBarButtonItem alloc] initWithImage:[UIImage systemImageNamed:@"arrow.counterclockwise"] style:UIBarButtonItemStylePlain target:self action:@selector(resetView)];
    self.navigationItem.rightBarButtonItem.accessibilityLabel=@"Ansicht zurücksetzen";
    UIStackView *body=[UIStackView new];body.axis=UILayoutConstraintAxisVertical;body.spacing=12;body.translatesAutoresizingMaskIntoConstraints=NO;[self.view addSubview:body];
    UILayoutGuide *safe=self.view.safeAreaLayoutGuide;
    [NSLayoutConstraint activateConstraints:@[[body.topAnchor constraintEqualToAnchor:safe.topAnchor constant:8],[body.leadingAnchor constraintEqualToAnchor:safe.leadingAnchor constant:16],[body.trailingAnchor constraintEqualToAnchor:safe.trailingAnchor constant:-16],[body.bottomAnchor constraintEqualToAnchor:safe.bottomAnchor constant:-8]]];
    _selector=[UIButton buttonWithType:UIButtonTypeSystem];_selector.accessibilityIdentifier=@"model.selector";_selector.showsMenuAsPrimaryAction=YES;[_selector.heightAnchor constraintGreaterThanOrEqualToConstant:44].active=YES;[body addArrangedSubview:_selector];
    _viewer=[[SCNView alloc] initWithFrame:CGRectZero options:nil];_viewer.backgroundColor=[UIColor colorWithWhite:.94 alpha:1];_viewer.layer.cornerRadius=18;_viewer.clipsToBounds=YES;_viewer.allowsCameraControl=YES;_viewer.autoenablesDefaultLighting=YES;
    _viewer.antialiasingMode=SCNAntialiasingModeMultisampling4X;_viewer.accessibilityLabel=@"Drehbares Bauteilmodell";[body addArrangedSubview:_viewer];
    [_viewer setContentHuggingPriority:UILayoutPriorityDefaultLow forAxis:UILayoutConstraintAxisVertical];
    UITapGestureRecognizer *tap=[[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(tapped:)];[_viewer addGestureRecognizer:tap];
    UIScrollView *notes=[UIScrollView new];[body addArrangedSubview:notes];
    NSLayoutConstraint *notesHeight=[notes.heightAnchor constraintEqualToAnchor:safe.heightAnchor multiplier:.29];notesHeight.active=YES;
    UIStackView *text=[UIStackView new];text.axis=UILayoutConstraintAxisVertical;text.spacing=6;text.translatesAutoresizingMaskIntoConstraints=NO;[notes addSubview:text];UILayoutGuide *area=notes.contentLayoutGuide;
    [NSLayoutConstraint activateConstraints:@[[text.topAnchor constraintEqualToAnchor:area.topAnchor],[text.bottomAnchor constraintEqualToAnchor:area.bottomAnchor],[text.leadingAnchor constraintEqualToAnchor:area.leadingAnchor],[text.trailingAnchor constraintEqualToAnchor:area.trailingAnchor],[text.widthAnchor constraintEqualToAnchor:notes.frameLayoutGuide.widthAnchor]]];
    _part=[UIButton buttonWithType:UIButtonTypeSystem];_part.accessibilityIdentifier=@"model.parts";_part.showsMenuAsPrimaryAction=YES;[_part.heightAnchor constraintGreaterThanOrEqualToConstant:44].active=YES;[text addArrangedSubview:_part];
    _detail=[UILabel new];_detail.accessibilityIdentifier=@"model.description";_detail.numberOfLines=0;_detail.font=[UIFont preferredFontForTextStyle:UIFontTextStyleBody];_detail.adjustsFontForContentSizeCategory=YES;[text addArrangedSubview:_detail];
    [self selectModel:MIN(3,MAX(0,self.initialModel))];
}
- (void)resetView{
    _camera.position=xyz(3.5,2.1,5.7);[_camera lookAt:xyz(0,0,0)];_viewer.pointOfView=_camera;_viewer.defaultCameraController.target=xyz(0,0,0);
}
- (void)selectModel:(NSInteger)n{
    _model=n;_selected=-1;
    SCNScene *scene=[SCNScene scene];_viewer.scene=scene;_camera=[SCNNode node];_camera.camera=[SCNCamera camera];_camera.camera.fieldOfView=38;[scene.rootNode addChildNode:_camera];[self resetView];
    SCNNode *object=[SCNNode node];[scene.rootNode addChildNode:object];
    _groups=[NSMutableArray array];for(NSArray *unused in partsFor(n)){(void)unused;SCNNode *g=[SCNNode node];[object addChildNode:g];[_groups addObject:g];}
    if(n==0){object.eulerAngles=xyz(0,0,1.15);rod(_groups[0],xyz(0,-.8,0),xyz(0,.8,0),.34);winding(_groups[1],0,.36,1.48,10,.034);
        for(int s=-1;s<=1;s+=2){rod(_groups[2],xyz(0,s*.77,0),xyz(0,s*.96,0),.36);rod(_groups[2],xyz(0,s*.95,0),xyz(0,s*1.72,0),.045);}
    }else if(n==1){winding(_groups[0],0,.53,1.9,8,.072);rod(_groups[1],xyz(0,-1.24,0),xyz(0,1.24,0),.41);
    }else if(n==2){box(_groups[0],-.39,0,0,.1,1.8,1.5);box(_groups[1],0,0,0,.68,1.75,1.45);box(_groups[2],.39,0,0,.1,1.8,1.5);
        rod(_groups[0],xyz(-.44,0,0),xyz(-1.5,0,0),.045);rod(_groups[2],xyz(.44,0,0),xyz(1.5,0,0),.045);
    }else{for(int s=-1;s<=1;s+=2){box(_groups[1],s*.8,0,0,.38,1.88,.38);box(_groups[1],0,s*1.04,0,1.98,.24,.38);}
        winding(_groups[0],-.8,.36,1.45,8,.065);winding(_groups[2],.8,.36,1.45,4,.075);}
    __weak SFModels *weak=self;NSMutableArray *choices=[NSMutableArray array];NSArray *names=modelNames();
    for(NSInteger j=0;j<names.count;j++){UIAction *a=[UIAction actionWithTitle:names[j] image:nil identifier:nil handler:^(UIAction *action){[weak selectModel:j];}];a.state=j==n?UIMenuElementStateOn:UIMenuElementStateOff;[choices addObject:a];}
    _selector.menu=[UIMenu menuWithTitle:@"Modell auswählen" children:choices];
    UIButtonConfiguration *cfg=[UIButtonConfiguration grayButtonConfiguration];cfg.title=names[n];cfg.image=[UIImage systemImageNamed:@"chevron.down"];cfg.imagePlacement=NSDirectionalRectEdgeTrailing;cfg.imagePadding=10;cfg.baseForegroundColor=UIColor.blackColor;_selector.configuration=cfg;
    [self selectPart:-1];
}
- (void)selectPart:(NSInteger)which{
    _selected=which;NSArray *parts=partsFor(_model);
    for(NSInteger i=0;i<_groups.count;i++){
        CGFloat shade=(CGFloat[]){.32,.68,.44}[i];if(_model==2)shade=i==1?.76:.33;
        SCNMaterial *mat=[SCNMaterial material];mat.doubleSided=YES;mat.diffuse.contents=[UIColor colorWithWhite:shade alpha:1];
        mat.specular.contents=[UIColor colorWithWhite:.4 alpha:1];mat.transparency=(which>=0&&which!=i)?.17:1.;
        for(SCNNode *n in _groups[i].childNodes)n.geometry.materials=@[mat];
    }
    __weak SFModels *weak=self;NSMutableArray *actions=[NSMutableArray array];
    for(NSInteger i=-1;i<(NSInteger)parts.count;i++){
        NSString *name=i<0?@"Gesamtansicht":parts[i][0];UIAction *a=[UIAction actionWithTitle:name image:nil identifier:nil handler:^(UIAction *action){[weak selectPart:i];}];a.state=i==which?UIMenuElementStateOn:UIMenuElementStateOff;[actions addObject:a];}
    _part.menu=[UIMenu menuWithTitle:@"Bestandteil auswählen" children:actions];
    UIButtonConfiguration *cfg=[UIButtonConfiguration plainButtonConfiguration];cfg.title=which<0?@"Bestandteil auswählen":parts[which][0];cfg.image=[UIImage systemImageNamed:@"scope"];cfg.imagePadding=8;_part.configuration=cfg;
    _detail.text=which<0?@"Ziehe zum Drehen. Zoome mit zwei Fingern. Tippe auf einen Bestandteil, um seine Funktion zu sehen.":parts[which][1];
}
- (void)tapped:(UITapGestureRecognizer *)tap{
    NSArray *hits=[_viewer hitTest:[tap locationInView:_viewer] options:nil];
    for(SCNHitTestResult *hit in hits){SCNNode *n=hit.node;
        while(n){NSUInteger pos=[_groups indexOfObjectIdenticalTo:n];if(pos!=NSNotFound){[self selectPart:pos];return;}n=n.parentNode;}}
    [self selectPart:-1];
}
@end
