#import <XCTest/XCTest.h>

@interface StromformUITests : XCTestCase @end
@implementation StromformUITests
- (void)testLearningAndTools {
    XCUIApplication *app=[XCUIApplication new];[app launch];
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
    [app terminate];[app launch];
    XCTAssertTrue([app.buttons[@"model.browser"] waitForExistenceWithTimeout:10]);
    [app.buttons[@"model.browser"] tap];
    XCTAssertTrue(app.buttons[@"model.selector"].exists);
    [app.buttons[@"model.selector"] tap];[app.buttons[@"Transformator"] tap];
    [app.buttons[@"model.parts"] tap];[app.buttons[@"Sekundärwicklung"] tap];
    XCTAssertTrue([app.staticTexts[@"model.description"].label containsString:@"Windungsverhältnis"]);
}
@end
