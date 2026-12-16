#import <Flutter/Flutter.h>

NS_ASSUME_NONNULL_BEGIN
@interface AmapLocationStreamManager : NSObject
+ (instancetype)sharedInstance;
@property(nonatomic, strong) NSObject<FlutterStreamHandler>* streamHandler;
@property(nonatomic, copy, nullable) FlutterEventSink eventSink;
@end
NS_ASSUME_NONNULL_END
