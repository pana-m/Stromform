#import "Kurs.h"
#import <math.h>
static NSString *const storageKey=@"StromformNative.Lernstand.1";

@implementation SFKurs
+ (instancetype)shared {
    static SFKurs *kurs; static dispatch_once_t once;
    dispatch_once(&once, ^{ kurs=[SFKurs new]; });
    return kurs;
}
- (instancetype)init {
    if ((self=[super init])) {
        NSData *bytes=[NSData dataWithContentsOfURL:[[NSBundle mainBundle] URLForResource:@"Kurs" withExtension:@"json"]];
        NSDictionary *data=bytes ? [NSJSONSerialization JSONObjectWithData:bytes options:0 error:NULL] : nil;
        _basics=data[@"basics"]; _modules=data[@"catalog"]; _cases=data[@"cases"]; _questions=data[@"bank"]; _sources=data[@"sources"];
        NSDictionary *stored=[[NSUserDefaults standardUserDefaults] dictionaryForKey:storageKey];
        _progress=[stored[@"progress"] mutableCopy] ?: [NSMutableDictionary dictionary];
        _history=stored[@"history"] ?: @[]; _session=[stored[@"session"] mutableCopy];
    }
    return self;
}
- (void)save {
    NSMutableDictionary *d=[@{@"progress":_progress,@"history":_history} mutableCopy];
    if (_session) d[@"session"]=_session;
    [[NSUserDefaults standardUserDefaults] setObject:d forKey:storageKey];
}
static NSArray *shuffled(NSArray *list) {
    NSMutableArray *result=[list mutableCopy];
    for (NSUInteger i=result.count;i>1;i--) [result exchangeObjectAtIndex:i-1 withObjectAtIndex:arc4random_uniform((uint32_t)i)];
    return result;
}
- (void)start:(NSString *)title ids:(NSArray *)ids exam:(BOOL)exam {
    if (!ids.count) return;
    NSMutableDictionary *options=[NSMutableDictionary dictionary];
    for (NSString *qid in ids) {
        NSDictionary *q=_questions[qid]; NSArray *order=shuffled(q[@"options"]);
        if ([q[@"type"] isEqual:@"order"] && [order isEqual:q[@"answer"]] && order.count>1) {
            NSMutableArray *rotated=[order mutableCopy]; [rotated exchangeObjectAtIndex:0 withObjectAtIndex:1]; order=rotated;
        }
        options[qid]=order;
    }
    _session=[@{@"title":title,@"ids":exam?ids:shuffled(ids),@"exam":@(exam),@"index":@0,@"graded":@NO,@"answers":@[],@"options":options} mutableCopy];
    [self save];
}
- (NSDictionary *)question {
    if (!_session) return nil;
    NSArray *ids=_session[@"ids"]; NSUInteger i=[_session[@"index"] unsignedIntegerValue];
    return i<ids.count?_questions[ids[i]]:nil;
}
- (void)setDraft:(id)value { if(!_session || [_session[@"graded"] boolValue])return; _session[@"draft"]=value;[self save]; }
static NSNumber *decimalValue(NSString *s) {
    if (![s isKindOfClass:NSString.class])return nil;
    NSString *clean=[[s stringByTrimmingCharactersInSet:NSCharacterSet.whitespaceAndNewlineCharacterSet] stringByReplacingOccurrencesOfString:@"," withString:@"."];
    if (!clean.length || [clean rangeOfString:@"^[+-]?([0-9]+([.][0-9]+)?|[.][0-9]+)$" options:NSRegularExpressionSearch].location==NSNotFound)return nil;
    double v=clean.doubleValue; return isfinite(v)?@(v):nil;
}
- (BOOL)canSubmit {
    NSDictionary *q=self.question; id value=_session[@"draft"];
    if ([q[@"type"] isEqual:@"calc"])return decimalValue(value)!=nil;
    if ([q[@"type"] isEqual:@"order"])return [value isKindOfClass:NSArray.class] && [value count]==[q[@"options"] count];
    return value && [q[@"options"] containsObject:value];
}
- (void)record:(NSDictionary *)r {
    NSString *key=r[@"id"];NSUInteger n=[_progress[key][@"attempts"] unsignedIntegerValue];
    _progress[key]=@{@"ok":r[@"ok"],@"attempts":@(n+1)};
}
- (void)submit {
    if ([_session[@"graded"] boolValue] || !self.canSubmit)return;
    NSDictionary *q=self.question; id v=_session[@"draft"]; BOOL ok;
    if ([q[@"type"] isEqual:@"calc"])ok=fabs(decimalValue(v).doubleValue-[q[@"answer"] doubleValue])<=[q[@"tol"] doubleValue]+1e-9;
    else ok=[v isEqual:q[@"answer"]];
    NSDictionary *r=@{@"id":q[@"id"],@"value":v,@"ok":@(ok)};
    _session[@"answers"]=[_session[@"answers"] arrayByAddingObject:r];_session[@"graded"]=@YES;
    if ([_session[@"exam"] boolValue]) [self advance];
    else {[self record:r]; [self save];}
}
- (void)advance {
    if(![_session[@"graded"] boolValue])return;
    NSUInteger next=[_session[@"index"] unsignedIntegerValue]+1;
    if(next<[_session[@"ids"] count]) {
        _session[@"index"]=@(next);_session[@"graded"]=@NO;[_session removeObjectForKey:@"draft"];
    } else {
        NSUInteger points=0;
        for(NSDictionary *r in _session[@"answers"]) {points+=[r[@"ok"] boolValue];if([_session[@"exam"] boolValue])[self record:r];}
        NSDictionary *run=@{@"score":@(points),@"title":_session[@"title"],@"answers":_session[@"answers"],@"date":[NSDate date]};
        NSMutableArray *runs=[_history mutableCopy];[runs insertObject:run atIndex:0];if(runs.count>40)[runs removeLastObject];_history=runs;_session=nil;
    }
    [self save];
}
- (NSArray *)mistakes {
    NSMutableArray *ids=[NSMutableArray array];
    for(NSString *key in _progress)if(![_progress[key][@"ok"] boolValue] && _questions[key])[ids addObject:key];
    return ids;
}
- (NSDictionary *)context:(NSString *)qid {
    for(NSDictionary *c in _cases)if([c[@"ids"] containsObject:qid])return c;
    return nil;
}
@end
