# amap_location_kit

轻量级 Flutter 高德原生定位插件。直接使用高德官方 Android / iOS 定位 SDK。

## 配置

### 1. API Key 与隐私声明

```dart
AmapLocationKit.setApiKey(androidKey: 'YOUR_ANDROID_KEY', iosKey: 'YOUR_IOS_KEY');
AmapLocationKit.updatePrivacyShow(hasContains: true, hasShow: true);
AmapLocationKit.updatePrivacyAgree(true);
```

隐私合规方法必须在开始定位之前调用，具体请参考高德 SDK 隐私合规指南。

### 2. Android 依赖

本插件把 `com.amap.api:location:6.4.9` 声明为 `compileOnly`，避免与 `amap_map_kit`（其 `3dmap` 已内置高德定位类）同时使用时出现 Duplicate class。

- **同时使用 `amap_map_kit` 和 `amap_location_kit`**：无需额外配置 Android 依赖；
- **只使用 `amap_location_kit`**：在 App 的 `android/app/build.gradle(.kts)` 中添加：

```kotlin
dependencies {
    implementation("com.amap.api:location:6.4.9")
}
```

### 3. 权限

Android `AndroidManifest.xml`：

```xml
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION" />
<uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION" />
```

iOS `Info.plist`：

```xml
<key>NSLocationWhenInUseUsageDescription</key>
<string>需要获取您的位置信息用于打卡与地图展示</string>
```

调用 `start()` 之前，请在 Dart 侧申请运行时定位权限（例如使用 `permission_handler`）。

## 使用示例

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

// 不再需要时停止并释放
await location.stop();
await location.dispose();
```

## 定位参数

`AmapLocationOption`：

- `needAddress`：是否返回逆地理地址信息（默认 `true`）
- `onceLocation`：单次定位还是连续定位（默认 `false`）
- `locationInterval`：Android 定位间隔（毫秒，默认 2000）
- `locationMode`：Android 定位模式（低功耗 / 仅设备 / 高精度）
- `geoLanguage`：逆地理语言
- `desiredAccuracy`：iOS 期望定位精度
- `distanceFilter`：iOS 最小更新距离（米，负数表示不限制）
- `pausesLocationUpdatesAutomatically`：iOS 是否允许系统自动暂停定位

`AmapLocationResult` 常用字段：

- `success`、`latitude`、`longitude`、`accuracy`
- `address`、`province`、`city`、`district`、`street`、`adCode`
- `errorCode`、`errorInfo`（失败时）

## 说明

- iOS podspec 锁定 `AMapLocation 2.11.0`、`AMapFoundation 1.8.2`，与插件原生代码配套验证。
- 本插件与高德官方无隶属关系，使用高德原生 SDK 需遵守高德开放平台相关许可协议。
- 仓库：<https://github.com/hutaoao/flutter_amap_kit>
- 问题反馈：<https://github.com/hutaoao/flutter_amap_kit/issues>
