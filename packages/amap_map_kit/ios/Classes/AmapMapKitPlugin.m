#import "AmapMapKitPlugin.h"
#import "AmapMapKitFactory.h"

@implementation AmapMapKitPlugin

+ (void)registerWithRegistrar:(NSObject<FlutterPluginRegistrar>*)registrar {
  AmapMapKitFactory* factory = [[AmapMapKitFactory alloc] initWithRegistrar:registrar];
  [registrar registerViewFactory:factory
                          withId:@"amap_map_kit_view"
      gestureRecognizersBlockingPolicy:
          FlutterPlatformViewGestureRecognizersBlockingPolicyWaitUntilTouchesEnded];
}

@end
