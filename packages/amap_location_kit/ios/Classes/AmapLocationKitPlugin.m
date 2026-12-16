#import "AmapLocationKitPlugin.h"
#import "AmapLocationStreamManager.h"

#import <AMapFoundationKit/AMapFoundationKit.h>
#import <AMapLocationKit/AMapLocationKit.h>

@interface AmapLocationKitManager : AMapLocationManager
@property(nonatomic, assign) BOOL onceLocation;
@property(nonatomic, copy) NSString* pluginKey;
@property(nonatomic, copy, nullable) NSString* fullAccuracyPurposeKey;
@end

@implementation AmapLocationKitManager
@end

@interface AmapLocationKitPlugin () <AMapLocationManagerDelegate>
@property(nonatomic, strong) NSMutableDictionary<NSString*, AmapLocationKitManager*>* managers;
@end

@implementation AmapLocationKitPlugin

+ (void)registerWithRegistrar:(NSObject<FlutterPluginRegistrar>*)registrar {
  FlutterMethodChannel* channel =
      [FlutterMethodChannel methodChannelWithName:@"amap_location_kit"
                                  binaryMessenger:[registrar messenger]];
  AmapLocationKitPlugin* instance = [[AmapLocationKitPlugin alloc] init];
  [registrar addMethodCallDelegate:instance channel:channel];

  FlutterEventChannel* eventChannel =
      [FlutterEventChannel eventChannelWithName:@"amap_location_kit_stream"
                                binaryMessenger:[registrar messenger]];
  [eventChannel setStreamHandler:[AmapLocationStreamManager sharedInstance].streamHandler];
}

- (instancetype)init {
  self = [super init];
  if (self) {
    _managers = [NSMutableDictionary dictionary];
  }
  return self;
}

- (void)handleMethodCall:(FlutterMethodCall*)call result:(FlutterResult)result {
  if ([@"startLocation" isEqualToString:call.method]) {
    [self startLocation:call result:result];
  } else if ([@"stopLocation" isEqualToString:call.method]) {
    [self stopLocation:call];
    result(nil);
  } else if ([@"setLocationOption" isEqualToString:call.method]) {
    [self setLocationOption:call];
    result(nil);
  } else if ([@"destroy" isEqualToString:call.method]) {
    [self destroyLocation:call];
    result(nil);
  } else if ([@"setApiKey" isEqualToString:call.method]) {
    NSDictionary* args = call.arguments;
    NSString* apiKey = [args isKindOfClass:[NSDictionary class]] ? args[@"ios"] : nil;
    if ([apiKey isKindOfClass:[NSString class]] && apiKey.length > 0) {
      [AMapServices sharedServices].apiKey = apiKey;
      result(nil);
    } else {
      result([FlutterError errorWithCode:@"INVALID_KEY"
                                 message:@"iOS API key is required"
                                 details:nil]);
    }
  } else if ([@"updatePrivacyStatement" isEqualToString:call.method]) {
    [self updatePrivacyStatement:call.arguments];
    result(nil);
  } else {
    result(FlutterMethodNotImplemented);
  }
}

- (void)updatePrivacyStatement:(id)arguments {
  if (![arguments isKindOfClass:[NSDictionary class]]) return;
  NSDictionary* args = arguments;
  if (args[@"hasContains"] != nil && args[@"hasShow"] != nil) {
    BOOL hasShow = [args[@"hasShow"] boolValue];
    BOOL hasContains = [args[@"hasContains"] boolValue];
    [AMapLocationManager updatePrivacyShow:hasShow ? AMapPrivacyShowStatusDidShow
                                                : AMapPrivacyShowStatusNotShow
                              privacyInfo:hasContains ? AMapPrivacyInfoStatusDidContain
                                                       : AMapPrivacyInfoStatusNotContain];
  }
  if (args[@"hasAgree"] != nil) {
    BOOL hasAgree = [args[@"hasAgree"] boolValue];
    [AMapLocationManager updatePrivacyAgree:hasAgree ? AMapPrivacyAgreeStatusDidAgree
                                                     : AMapPrivacyAgreeStatusNotAgree];
  }
}

- (AmapLocationKitManager*)managerForCall:(FlutterMethodCall*)call {
  if (!call || ![call.arguments isKindOfClass:[NSDictionary class]]) return nil;
  NSString* pluginKey = call.arguments[@"pluginKey"];
  if (![pluginKey isKindOfClass:[NSString class]] || pluginKey.length == 0) return nil;
  AmapLocationKitManager* manager = nil;
  @synchronized(self) {
    manager = _managers[pluginKey];
    if (manager == nil) {
      manager = [[AmapLocationKitManager alloc] init];
      manager.pluginKey = pluginKey;
      manager.locatingWithReGeocode = YES;
      manager.delegate = self;
      _managers[pluginKey] = manager;
    }
  }
  return manager;
}

- (void)startLocation:(FlutterMethodCall*)call result:(FlutterResult)result {
  AmapLocationKitManager* manager = [self managerForCall:call];
  if (manager == nil) {
    result([FlutterError errorWithCode:@"INVALID_ARGS"
                               message:@"pluginKey is required"
                               details:nil]);
    return;
  }
  if (manager.onceLocation) {
    [manager requestLocationWithReGeocode:manager.locatingWithReGeocode
                          completionBlock:^(CLLocation* location,
                                            AMapLocationReGeocode* regeocode,
                                            NSError* error) {
                            [self handlePlugin:manager.pluginKey
                                      location:location
                                     reGeocode:regeocode
                                         error:error];
                          }];
  } else {
    [manager startUpdatingLocation];
  }
  result(nil);
}

- (void)stopLocation:(FlutterMethodCall*)call {
  AmapLocationKitManager* manager = [self managerForCall:call];
  if (manager) [manager stopUpdatingLocation];
}

- (void)destroyLocation:(FlutterMethodCall*)call {
  AmapLocationKitManager* manager = [self managerForCall:call];
  if (manager == nil) return;
  [manager stopUpdatingLocation];
  manager.delegate = nil;
  @synchronized(self) {
    [_managers removeObjectForKey:manager.pluginKey];
  }
}

- (void)setLocationOption:(FlutterMethodCall*)call {
  AmapLocationKitManager* manager = [self managerForCall:call];
  if (!manager) return;
  NSDictionary* args = call.arguments;
  NSNumber* needAddress = args[@"needAddress"];
  if (needAddress) manager.locatingWithReGeocode = [needAddress boolValue];

  NSNumber* onceLocation = args[@"onceLocation"];
  if (onceLocation) manager.onceLocation = [onceLocation boolValue];

  NSNumber* pauses = args[@"pausesLocationUpdatesAutomatically"];
  if (pauses) manager.pausesLocationUpdatesAutomatically = [pauses boolValue];

  NSNumber* desiredAccuracy = args[@"desiredAccuracy"];
  if (desiredAccuracy) {
    switch (desiredAccuracy.integerValue) {
      case 1:
        manager.desiredAccuracy = kCLLocationAccuracyBestForNavigation;
        break;
      case 2:
        manager.desiredAccuracy = kCLLocationAccuracyNearestTenMeters;
        break;
      case 3:
        manager.desiredAccuracy = kCLLocationAccuracyHundredMeters;
        break;
      case 4:
        manager.desiredAccuracy = kCLLocationAccuracyKilometer;
        break;
      case 5:
        manager.desiredAccuracy = kCLLocationAccuracyThreeKilometers;
        break;
      default:
        manager.desiredAccuracy = kCLLocationAccuracyBest;
        break;
    }
  }

  NSNumber* distanceFilter = args[@"distanceFilter"];
  if (distanceFilter) {
    double value = distanceFilter.doubleValue;
    if (value < 0) {
      manager.distanceFilter = kCLDistanceFilterNone;
    } else if (value > 0) {
      manager.distanceFilter = value;
    }
  }
}

- (NSString*)formatTime:(NSDate*)date {
  NSDateFormatter* formatter = [[NSDateFormatter alloc] init];
  formatter.dateFormat = @"yyyy-MM-dd HH:mm:ss";
  return [formatter stringFromDate:date ?: [NSDate date]];
}

- (void)handlePlugin:(NSString*)pluginKey
            location:(CLLocation*)location
           reGeocode:(AMapLocationReGeocode*)reGeocode
               error:(NSError*)error {
  FlutterEventSink sink = [AmapLocationStreamManager sharedInstance].eventSink;
  if (pluginKey.length == 0 || sink == nil) return;
  NSMutableDictionary* dic = [NSMutableDictionary dictionary];
  dic[@"pluginKey"] = pluginKey;
  dic[@"callbackTime"] = [self formatTime:[NSDate date]];

  if (location) {
    dic[@"locTime"] = [self formatTime:location.timestamp];
    dic[@"locationType"] = @1;
    dic[@"latitude"] = @(location.coordinate.latitude);
    dic[@"longitude"] = @(location.coordinate.longitude);
    dic[@"accuracy"] = @(location.horizontalAccuracy);
    dic[@"altitude"] = @(location.altitude);
    dic[@"bearing"] = @(location.course);
    dic[@"speed"] = @(location.speed);
    if (reGeocode) {
      if (reGeocode.country) dic[@"country"] = reGeocode.country;
      if (reGeocode.province) dic[@"province"] = reGeocode.province;
      if (reGeocode.city) dic[@"city"] = reGeocode.city;
      if (reGeocode.district) dic[@"district"] = reGeocode.district;
      if (reGeocode.street) dic[@"street"] = reGeocode.street;
      if (reGeocode.number) dic[@"streetNumber"] = reGeocode.number;
      if (reGeocode.citycode) dic[@"cityCode"] = reGeocode.citycode;
      if (reGeocode.adcode) dic[@"adCode"] = reGeocode.adcode;
      if (reGeocode.formattedAddress) {
        dic[@"address"] = reGeocode.formattedAddress;
        dic[@"description"] = reGeocode.formattedAddress;
      }
    }
  } else {
    dic[@"errorCode"] = @-1;
    dic[@"errorInfo"] = @"location is null";
  }
  if (error) {
    dic[@"errorCode"] = @(error.code);
    dic[@"errorInfo"] = error.localizedDescription ?: @"location error";
  }

  dispatch_async(dispatch_get_main_queue(), ^{
    sink(dic);
  });
}

- (void)amapLocationManager:(AMapLocationManager*)manager
         didUpdateLocation:(CLLocation*)location
                   reGeocode:(AMapLocationReGeocode*)reGeocode {
  [self handlePlugin:((AmapLocationKitManager*)manager).pluginKey
            location:location
           reGeocode:reGeocode
               error:nil];
}

- (void)amapLocationManager:(AMapLocationManager*)manager
           didFailWithError:(NSError*)error {
  [self handlePlugin:((AmapLocationKitManager*)manager).pluginKey
            location:nil
           reGeocode:nil
               error:error];
}

- (void)amapLocationManager:(AMapLocationManager*)manager
       doRequireLocationAuth:(CLLocationManager*)locationManager {
  [locationManager requestWhenInUseAuthorization];
}

@end
