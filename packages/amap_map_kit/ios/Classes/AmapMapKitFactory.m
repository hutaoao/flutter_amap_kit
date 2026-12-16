#import "AmapMapKitFactory.h"
#import "AmapMapKitView.h"

@implementation AmapMapKitFactory {
  NSObject<FlutterPluginRegistrar>* _registrar;
}

- (instancetype)initWithRegistrar:(NSObject<FlutterPluginRegistrar>*)registrar {
  self = [super init];
  if (self) {
    _registrar = registrar;
  }
  return self;
}

- (NSObject<FlutterMessageCodec>*)createArgsCodec {
  return [FlutterStandardMessageCodec sharedInstance];
}

- (NSObject<FlutterPlatformView>*)createWithFrame:(CGRect)frame
                                   viewIdentifier:(int64_t)viewId
                                        arguments:(id _Nullable)args {
  return [[AmapMapKitView alloc] initWithFrame:frame
                                 viewIdentifier:viewId
                                      arguments:args
                                      registrar:_registrar];
}
@end
