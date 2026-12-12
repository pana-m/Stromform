#import <XCTest/XCTest.h>

@interface StromformUITests : XCTestCase @end
@implementation StromformUITests
- (void)testWorkshop {
    XCUIApplication *app=[XCUIApplication new];
    [app launch];
    XCTAssertTrue([app.buttons[@"build"] waitForExistenceWithTimeout:15]);
    [app.buttons[@"build"] tap];
    for(NSString *key in @[@"0",@"2",@"3",@"6",@"7",@"1"]){
        [app.buttons[[@"pin." stringByAppendingString:key]] tap];
    }
    [app.buttons[@"verify"] tap];
    XCTAssertTrue([app.staticTexts[@"board.status"].label containsString:@"Gelöst"]);
    [app terminate];
    [app launch];
    [app.buttons[@"plans"] tap];
    [app.buttons[@"plan.toggle"] tap];
    [app.segmentedControls.buttons[@"Aufgelöst"] tap];
    XCTAssertTrue(app.staticTexts[@"Aufgelöste Darstellung"].exists);
}
- (void)testLearningAndTools {
    XCUIApplication *app=[XCUIApplication new];[app launch];
    [app.buttons[@"Training"].firstMatch tap];
    XCUIElement *basics=app.buttons[@"Grundkurs"];
    XCTAssertTrue([basics waitForExistenceWithTimeout:15]);
    [basics tap];
    [app.buttons[@"basic.1"] tap];
    [app.buttons[@"Zum Beispiel"] tap];
    XCTAssertTrue(app.staticTexts[@"Beispiel"].exists);
    [app.buttons[@"Zur Übung"] tap];[app.buttons[@"Übung starten"] tap];
    XCTAssertTrue(app.buttons[@"Taschenrechner"].exists);
    [app.buttons[@"Taschenrechner"] tap];
    for(NSString *key in @[@"2",@"+",@"3",@"×",@"4",@"="])[app.buttons[[@"key." stringByAppendingString:key]] tap];
    XCTAssertEqualObjects(app.staticTexts[@"calculator.result"].label,@"14");
    for(NSString *key in @[@"AC",@"1",@"a⁄b",@"3",@"+",@"1",@"a⁄b",@"6",@"="])[app.buttons[[@"key." stringByAppendingString:key]] tap];
    XCTAssertEqualObjects(app.staticTexts[@"calculator.result"].label,@"1 ⁄ 2");
    for(NSString *key in @[@"F⇄D"])[app.buttons[[@"key." stringByAppendingString:key]] tap];
    XCTAssertEqualObjects(app.staticTexts[@"calculator.result"].label,@"0,5");
    for(NSString *key in @[@"AC",@"sin",@"3",@"0",@")",@"="])[app.buttons[[@"key." stringByAppendingString:key]] tap];
    XCTAssertEqualObjects(app.staticTexts[@"calculator.result"].label,@"0,5");
    [app terminate];[app launch];
    XCTAssertTrue([app.buttons[@"model.browser"] waitForExistenceWithTimeout:10]);
    [app.buttons[@"model.browser"] tap];
    XCTAssertTrue(app.buttons[@"model.selector"].exists);
    [app.buttons[@"model.selector"] tap];[app.buttons[@"Transformator"] tap];
    [app.buttons[@"model.parts"] tap];[app.buttons[@"Sekundärwicklung"] tap];
    XCTAssertTrue([app.staticTexts[@"model.description"].label containsString:@"Windungsverhältnis"]);
}
@end
