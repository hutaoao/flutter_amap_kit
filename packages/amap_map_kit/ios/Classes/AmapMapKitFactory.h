#import <Flutter/Flutter.h>

NS_ASSUME_NONNULL_BEGIN

@interface AmapMapKitFactory : NSObject <FlutterPlatformViewFactory>
- (instancetype)initWithRegistrar:(NSObject<FlutterPluginRegistrar>*)registrar;
@end
NS_ASSUME_NONNULL_END
