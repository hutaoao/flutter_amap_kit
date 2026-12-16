#import "AmapLocationStreamManager.h"

@interface AmapLocationStreamHandler : NSObject <FlutterStreamHandler>
@end

@implementation AmapLocationStreamManager

+ (instancetype)sharedInstance {
  static dispatch_once_t onceToken;
  static AmapLocationStreamManager* manager = nil;
  dispatch_once(&onceToken, ^{
    manager = [[AmapLocationStreamManager alloc] init];
    manager.streamHandler = [[AmapLocationStreamHandler alloc] init];
  });
  return manager;
}

@end

@implementation AmapLocationStreamHandler

- (FlutterError*)onListenWithArguments:(id)arguments eventSink:(FlutterEventSink)eventSink {
  [AmapLocationStreamManager sharedInstance].eventSink = eventSink;
  return nil;
}

- (FlutterError*)onCancelWithArguments:(id)arguments {
  [AmapLocationStreamManager sharedInstance].eventSink = nil;
  return nil;
}

@end
