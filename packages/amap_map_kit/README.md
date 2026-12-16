# amap_map_kit

轻量级 Flutter 高德原生地图插件。通过很小的 PlatformView 桥接直接使用高德官方 Android / iOS 地图 SDK。

## 配置

### 1. 高德 API Key 与隐私声明

先在高德开放平台分别创建 Android Key 和 iOS Key，再传给 `AmapMapView`：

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

> 隐私声明必须在创建地图之前设置（`hasContains`：隐私政策中是否包含高德条款；`hasShow`：是否已弹窗展示；`hasAgree`：用户是否已同意）。请确保 App 已向用户展示自己的隐私政策并取得同意。

### 2. Android 权限

使用 `showMyLocation` 显示当前位置时，在 App 的 `AndroidManifest.xml` 中添加定位权限：

```xml
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION" />
<uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION" />
```

插件会自动引入高德地图 SDK：`com.amap.api:3dmap:10.0.600`（内含高德定位类）。

### 3. iOS 权限

当开启 `showMyLocation` 或同时使用 `amap_location_kit` 时，在 App 的 `Info.plist` 中添加：

```xml
<key>NSLocationWhenInUseUsageDescription</key>
<string>需要获取您的位置信息用于打卡与地图展示</string>
```

插件通过 CocoaPods 声明并锁定：`AMap3DMap 10.1.600`、`AMapFoundation 1.8.2`。

## 使用示例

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

## 主要参数

- `initialCenter` / `initialZoom`：初始中心点与缩放级别
- `showMyLocation`：是否显示高德定位蓝点
- `showMyLocationButton`：是否显示定位按钮（Android 生效，iOS 由业务层自绘）
- `compassEnabled`：是否显示指南针
- `zoomGesturesEnabled` / `scrollGesturesEnabled` / `rotateGesturesEnabled` / `tiltGesturesEnabled`：手势开关
- `polygons`：多边形围栏（`AmapPolygon`）
- `markers`：标记点（`AmapMarker`）
- `onMapCreated`：地图加载完成后回调，返回 `AmapMapController`

`AmapMapController` 提供：

```dart
await controller.moveCamera(
  target: const AmapLatLng(30.3245, 120.0918),
  zoom: 16,
);
await controller.setMyLocationEnabled(true);
```

## 说明

- iOS podspec 锁定了经过验证的高德 SDK 版本，避免下游升级导致编译问题。
- Android 依赖版本固定写在 `android/build.gradle`。
- 本插件与高德官方无隶属关系，使用高德原生 SDK 需遵守高德开放平台相关许可协议。
- 仓库：<https://github.com/hutaoao/flutter_amap_kit>
- 问题反馈：<https://github.com/hutaoao/flutter_amap_kit/issues>
