# amap_location_kit

Lightweight native AMap location plugin for Flutter. Uses the official AMap Android/iOS location SDKs directly.

## Setup

### 1. Keys and privacy

```dart
AmapLocationKit.setApiKey(androidKey: 'YOUR_ANDROID_KEY', iosKey: 'YOUR_IOS_KEY');
AmapLocationKit.updatePrivacyShow(hasContains: true, hasShow: true);
AmapLocationKit.updatePrivacyAgree(true);
```

Call the privacy methods before starting location. See the AMap SDK privacy compliance guide.

### 2. Android dependency

This plugin declares `com.amap.api:location:6.4.9` as `compileOnly` to avoid duplicate classes when used together with `amap_map_kit` (whose `3dmap` artifact already bundles AMap location classes).

- Using **both** `amap_map_kit` and `amap_location_kit`: no extra Android dependency is needed.
- Using **only** `amap_location_kit`: add this to your app's `android/app/build.gradle(.kts)`:

```kotlin
dependencies {
    implementation("com.amap.api:location:6.4.9")
}
```

### 3. Permissions

Android `AndroidManifest.xml`:

```xml
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION" />
<uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION" />
```

iOS `Info.plist`:

```xml
<key>NSLocationWhenInUseUsageDescription</key>
<string>需要获取您的位置信息用于打卡与地图展示</string>
```

Request runtime permission in Dart (for example with `permission_handler`) before calling `start()`.

## Usage

```dart
final location = AmapLocationKit();

location.onLocationChanged.listen((result) {
  if (result.success) {
    print('${result.latitude}, ${result.longitude} ${result.address}');
  }
});

await location.start(
  option: const AmapLocationOption(
    needAddress: true,
    onceLocation: false,
    locationInterval: 2000,
  ),
);

// Stop / release when done
await location.stop();
await location.dispose();
```

## Notes

- iOS podspec pins `AMapLocation` to `2.11.0` (tested with this plugin's Swift/ObjC code).
- This plugin has no affiliation with AMap. AMap SDK license terms apply to the native SDKs.
