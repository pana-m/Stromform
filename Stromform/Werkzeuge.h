#import <UIKit/UIKit.h>

@interface SFCalculator : UIViewController
@property(nonatomic,copy) void (^adopt)(NSString *number);
@end

@interface SFModels : UIViewController
// Index selects the initial object when opened from a related lesson.
@property(nonatomic) NSInteger initialModel;
@end
