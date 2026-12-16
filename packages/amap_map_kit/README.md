# amap_map_kit

Lightweight native AMap map view for Flutter. Uses the official AMap Android/iOS SDKs directly through a small PlatformView bridge.

## Setup

### 1. AMap keys

Create an Android key and an iOS key in the [AMap open platform](https://console.amap.com/), then pass them to `AmapMapView`:

```dart
AmapMapView(
  apiKeys: const AmapApiKeys(
    androidKey: 'YOUR_ANDROID_KEY',
    iosKey: 'YOUR_IOS_KEY',
  ),
  privacyStatement: const AmapPrivacyStatement(
    hasContains: true,
    hasShow: true,
    hasAgree: true,
  ),
)
```

> The privacy statement must be updated before creating the map. Ensure your privacy policy has been shown to and accepted by the user.

### 2. Android permissions

Add location permission in your app's `AndroidManifest.xml` when `showMyLocation` is enabled:

```xml
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION" />
<uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION" />
```

The plugin brings `com.amap.api:3dmap:10.0.600` automatically.

### 3. iOS permissions

Add the following key to your `Info.plist` when `showMyLocation` or `amap_location_kit` is used:

```xml
<key>NSLocationWhenInUseUsageDescription</key>
<string>需要获取您的位置信息用于打卡与地图展示</string>
```

The plugin declares `AMap3DMap` (`10.1.600`) and `AMapFoundation` (`1.8.2`) via CocoaPods.

## Usage

```dart
AmapMapView(
  apiKeys: keys,
  privacyStatement: privacy,
  initialCenter: const AmapLatLng(30.3245, 120.0918),
  initialZoom: 16,
  showMyLocation: true,
  polygons: const [
    AmapPolygon(
      id: 'fence-1',
      points: [
        AmapLatLng(30.3245, 120.0918),
        AmapLatLng(30.3219, 120.0870),
        AmapLatLng(30.3181, 120.0882),
      ],
    ),
  ],
  onMapCreated: (controller) {
    controller.moveCamera(target: const AmapLatLng(30.3245, 120.0918));
  },
)
```

## Notes

- iOS podspec pins the AMap SDK versions tested with this plugin.
- Android `compileOnly`/`implementation` versions are pinned in `android/build.gradle`.
- This plugin has no affiliation with AMap. AMap SDK license terms apply to the native SDKs.
