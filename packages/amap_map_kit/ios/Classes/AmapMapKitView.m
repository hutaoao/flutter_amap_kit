#import "AmapMapKitView.h"

#import <AMapFoundationKit/AMapFoundationKit.h>
#import <MAMapKit/MAMapKit.h>
#import <objc/runtime.h>

static char kAmapPolygonStyleKey;

static UIColor* AmapColorFromNumber(NSNumber* number) {
  if (number == nil || ![number isKindOfClass:[NSNumber class]]) {
    return UIColor.clearColor;
  }
  unsigned int value = [number unsignedIntValue];
  return [UIColor colorWithRed:((value & 0xFF0000) >> 16) / 255.0
                         green:((value & 0xFF00) >> 8) / 255.0
                          blue:(value & 0xFF) / 255.0
                         alpha:((value & 0xFF000000) >> 24) / 255.0];
}

@interface AmapMapKitView () <MAMapViewDelegate>
@property(nonatomic, strong) MAMapView* mapView;
@property(nonatomic, strong) FlutterMethodChannel* channel;
@property(nonatomic, strong) NSMutableArray<MAPolygon*>* polygons;
@property(nonatomic, strong) NSMutableArray<MAPointAnnotation*>* markers;
@property(nonatomic, assign) BOOL mapInitCompleted;
@property(nonatomic, copy, nullable) FlutterResult waitForMapResult;
@end

@implementation AmapMapKitView

- (instancetype)initWithFrame:(CGRect)frame
               viewIdentifier:(int64_t)viewId
                    arguments:(id _Nullable)args
                    registrar:(NSObject<FlutterPluginRegistrar>*)registrar {
  self = [super init];
  if (self) {
    NSDictionary* params = [args isKindOfClass:[NSDictionary class]] ? args : @{};

    NSDictionary* apiKeys = params[@"apiKeys"];
    if ([apiKeys isKindOfClass:[NSDictionary class]]) {
      NSString* iosKey = apiKeys[@"iosKey"];
      if ([iosKey isKindOfClass:[NSString class]] && iosKey.length > 0) {
        [AMapServices sharedServices].apiKey = iosKey;
      }
    }

    // Privacy APIs must be called before creating MAMapView.
    NSDictionary* privacy = params[@"privacyStatement"];
    if ([privacy isKindOfClass:[NSDictionary class]]) {
      BOOL hasShow = [privacy[@"hasShow"] boolValue];
      BOOL hasContains = [privacy[@"hasContains"] boolValue];
      BOOL hasAgree = [privacy[@"hasAgree"] boolValue];
      [MAMapView updatePrivacyShow:hasShow ? AMapPrivacyShowStatusDidShow
                                          : AMapPrivacyShowStatusNotShow
                       privacyInfo:hasContains ? AMapPrivacyInfoStatusDidContain
                                               : AMapPrivacyInfoStatusNotContain];
      [MAMapView updatePrivacyAgree:hasAgree ? AMapPrivacyAgreeStatusDidAgree
                                             : AMapPrivacyAgreeStatusNotAgree];
    }

    _channel = [FlutterMethodChannel
        methodChannelWithName:[NSString stringWithFormat:@"amap_map_kit_%lld", viewId]
              binaryMessenger:registrar.messenger];
    _polygons = [NSMutableArray array];
    _markers = [NSMutableArray array];

    _mapView = [[MAMapView alloc] initWithFrame:frame];
    _mapView.delegate = self;

    NSArray* center = params[@"initialCenter"];
    double latitude = 30.2741;
    double longitude = 120.1551;
    if ([center isKindOfClass:[NSArray class]] && center.count >= 2) {
      latitude = [center[0] doubleValue];
      longitude = [center[1] doubleValue];
    }
    double zoom = params[@"initialZoom"] != nil ? [params[@"initialZoom"] doubleValue] : 15.0;
    _mapView.centerCoordinate = CLLocationCoordinate2DMake(latitude, longitude);
    _mapView.zoomLevel = zoom;

    BOOL showMyLocation = [params[@"showMyLocation"] boolValue];
    _mapView.showsUserLocation = showMyLocation;
    _mapView.userTrackingMode = MAUserTrackingModeNone;

    BOOL compassEnabled = params[@"compassEnabled"] != nil
                              ? [params[@"compassEnabled"] boolValue]
                              : YES;
    _mapView.showsCompass = compassEnabled;
    _mapView.zoomEnabled =
        params[@"zoomGesturesEnabled"] != nil ? [params[@"zoomGesturesEnabled"] boolValue] : YES;
    _mapView.scrollEnabled =
        params[@"scrollGesturesEnabled"] != nil ? [params[@"scrollGesturesEnabled"] boolValue] : YES;
    _mapView.rotateEnabled =
        params[@"rotateGesturesEnabled"] != nil ? [params[@"rotateGesturesEnabled"] boolValue] : YES;

    [self replacePolygons:params[@"polygons"] markers:params[@"markers"]];

    __weak typeof(self) weakSelf = self;
    [_channel setMethodCallHandler:^(FlutterMethodCall* call, FlutterResult result) {
      [weakSelf handleMethodCall:call result:result];
    }];
  }
  return self;
}

- (UIView*)view {
  return _mapView;
}

- (void)handleMethodCall:(FlutterMethodCall*)call result:(FlutterResult)result {
  if ([call.method isEqualToString:@"waitForMap"]) {
    if (_mapInitCompleted) {
      result(nil);
    } else {
      _waitForMapResult = [result copy];
    }
  } else if ([call.method isEqualToString:@"moveCamera"]) {
    [self moveCamera:call.arguments result:result];
  } else if ([call.method isEqualToString:@"setMyLocationEnabled"]) {
    BOOL enabled = [call.arguments boolValue];
    _mapView.showsUserLocation = enabled;
    _mapView.userTrackingMode = MAUserTrackingModeNone;
    result(nil);
  } else if ([call.method isEqualToString:@"setMyLocationButtonEnabled"]) {
    // AMap iOS has no built-in "my location" button; keep API compatible.
    result(nil);
  } else if ([call.method isEqualToString:@"updateOverlays"]) {
    NSDictionary* args = call.arguments;
    [self replacePolygons:args[@"polygons"] markers:args[@"markers"]];
    result(nil);
  } else {
    result(FlutterMethodNotImplemented);
  }
}

- (void)moveCamera:(NSDictionary*)args result:(FlutterResult)result {
  if (![args isKindOfClass:[NSDictionary class]]) {
    result([FlutterError errorWithCode:@"INVALID_ARGS"
                               message:@"moveCamera arguments required"
                               details:nil]);
    return;
  }
  NSArray* target = args[@"target"];
  if (![target isKindOfClass:[NSArray class]] || target.count < 2) {
    result([FlutterError errorWithCode:@"INVALID_ARGS"
                               message:@"target must be [lat, lng]"
                               details:nil]);
    return;
  }
  CLLocationCoordinate2D coordinate =
      CLLocationCoordinate2DMake([target[0] doubleValue], [target[1] doubleValue]);
  double zoom = args[@"zoom"] != nil ? [args[@"zoom"] doubleValue] : _mapView.zoomLevel;
  BOOL animated = args[@"animated"] != nil ? [args[@"animated"] boolValue] : YES;
  double duration = args[@"duration"] != nil ? [args[@"duration"] doubleValue] / 1000.0 : 0.3;
  MAMapStatus* status =
      [MAMapStatus statusWithCenterCoordinate:coordinate
                                    zoomLevel:zoom
                               rotationDegree:_mapView.rotationDegree
                                 cameraDegree:_mapView.cameraDegree
                                 screenAnchor:_mapView.screenAnchor];
  [_mapView setMapStatus:status animated:animated duration:duration];
  result(nil);
}

- (void)replacePolygons:(id)polygonsArg markers:(id)markersArg {
  if (_polygons.count > 0) {
    [_mapView removeOverlays:_polygons];
    [_polygons removeAllObjects];
  }
  if (_markers.count > 0) {
    [_mapView removeAnnotations:_markers];
    [_markers removeAllObjects];
  }

  if ([polygonsArg isKindOfClass:[NSArray class]]) {
    for (id item in (NSArray*)polygonsArg) {
      if (![item isKindOfClass:[NSDictionary class]]) continue;
      NSDictionary* dict = item;
      NSArray* points = dict[@"points"];
      NSUInteger count = [points isKindOfClass:[NSArray class]] ? points.count : 0;
      if (count < 3) continue;
      CLLocationCoordinate2D* coords = malloc(sizeof(CLLocationCoordinate2D) * count);
      for (NSUInteger i = 0; i < count; i++) {
        NSArray* point = points[i];
        if ([point isKindOfClass:[NSArray class]] && point.count >= 2) {
          coords[i] =
              CLLocationCoordinate2DMake([point[0] doubleValue], [point[1] doubleValue]);
        } else {
          coords[i] = kCLLocationCoordinate2DInvalid;
        }
      }
      MAPolygon* polygon = [MAPolygon polygonWithCoordinates:coords count:count];
      free(coords);
      NSDictionary* style = @{
        @"strokeColor" : dict[@"strokeColor"] ?: @(0x80D21C1F),
        @"fillColor" : dict[@"fillColor"] ?: @(0x330000FF),
        @"strokeWidth" : dict[@"strokeWidth"] ?: @(2.0),
      };
      objc_setAssociatedObject(polygon, &kAmapPolygonStyleKey, style,
                               OBJC_ASSOCIATION_RETAIN_NONATOMIC);
      BOOL visible = dict[@"visible"] != nil ? [dict[@"visible"] boolValue] : YES;
      if (visible) {
        [_mapView addOverlay:polygon];
        [_polygons addObject:polygon];
      }
    }
  }

  if ([markersArg isKindOfClass:[NSArray class]]) {
    for (id item in (NSArray*)markersArg) {
      if (![item isKindOfClass:[NSDictionary class]]) continue;
      NSDictionary* dict = item;
      NSArray* position = dict[@"position"];
      if (![position isKindOfClass:[NSArray class]] || position.count < 2) continue;
      MAPointAnnotation* annotation = [[MAPointAnnotation alloc] init];
      annotation.coordinate =
          CLLocationCoordinate2DMake([position[0] doubleValue], [position[1] doubleValue]);
      annotation.title = [dict[@"title"] isKindOfClass:[NSString class]] ? dict[@"title"] : @"";
      annotation.subtitle =
          [dict[@"snippet"] isKindOfClass:[NSString class]] ? dict[@"snippet"] : @"";
      [_mapView addAnnotation:annotation];
      [_markers addObject:annotation];
    }
  }
}

- (void)completeMapReady {
  if (_mapInitCompleted) return;
  _mapInitCompleted = YES;
  if (_waitForMapResult) {
    _waitForMapResult(nil);
    _waitForMapResult = nil;
  }
}

- (void)mapInitComplete:(MAMapView*)mapView {
  [self completeMapReady];
}

- (void)mapViewDidFinishLoadingMap:(MAMapView*)mapView {
  [self completeMapReady];
}

- (MAOverlayRenderer*)mapView:(MAMapView*)mapView rendererForOverlay:(id<MAOverlay>)overlay {
  if ([overlay isKindOfClass:[MAPolygon class]]) {
    MAPolygon* polygon = (MAPolygon*)overlay;
    MAPolygonRenderer* renderer = [[MAPolygonRenderer alloc] initWithPolygon:polygon];
    NSDictionary* style = objc_getAssociatedObject(polygon, &kAmapPolygonStyleKey);
    if (style) {
      renderer.strokeColor = AmapColorFromNumber(style[@"strokeColor"]);
      renderer.fillColor = AmapColorFromNumber(style[@"fillColor"]);
      renderer.lineWidth = [style[@"strokeWidth"] doubleValue];
    }
    return renderer;
  }
  return nil;
}

- (MAAnnotationView*)mapView:(MAMapView*)mapView
           viewForAnnotation:(id<MAAnnotation>)annotation {
  if ([annotation isKindOfClass:[MAPointAnnotation class]]) {
    static NSString* reuseIdentifier = @"amap_map_kit_pin";
    MAPinAnnotationView* view =
        (MAPinAnnotationView*)[mapView dequeueReusableAnnotationViewWithIdentifier:reuseIdentifier];
    if (view == nil) {
      view = [[MAPinAnnotationView alloc] initWithAnnotation:annotation
                                              reuseIdentifier:reuseIdentifier];
      view.pinColor = MAPinAnnotationColorRed;
      view.canShowCallout = YES;
    } else {
      view.annotation = annotation;
    }
    return view;
  }
  return nil;
}

@end
