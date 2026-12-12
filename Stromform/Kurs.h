#import <Foundation/Foundation.h>

@interface SFKurs : NSObject
@property(nonatomic, strong, readonly) NSArray *modules, *cases, *basics;
@property(nonatomic, strong, readonly) NSDictionary *questions, *sources;
@property(nonatomic, strong, readonly) NSMutableDictionary *progress;
@property(nonatomic, strong, readonly) NSArray *history;
@property(nonatomic, strong, readonly) NSMutableDictionary *session;
+ (instancetype)shared;
- (void)start:(NSString *)title ids:(NSArray *)ids exam:(BOOL)exam;
- (void)setDraft:(id)value;
- (BOOL)canSubmit;
- (void)submit;
- (void)advance;
- (NSArray *)mistakes;
- (NSDictionary *)question;
- (NSDictionary *)context:(NSString *)qid;
@end
