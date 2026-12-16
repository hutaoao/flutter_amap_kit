# flutter_amap_kit

自建、轻量的 Flutter 高德（AMap）地图与定位插件集合。

高德官方已不再维护 Flutter 插件库，社区 `gmm_amap_*` 也存在 AGP 9 构建失败、长期缺少维护等问题。本仓库直接桥接高德官方 Android / iOS 原生 SDK，只封装业务真正需要的能力，代码量小、可持续维护，可独立发版供多个项目复用。

本仓库包含两个可独立发布到 pub.dev 的插件包：

- [`amap_map_kit`](packages/amap_map_kit)：原生高德地图（PlatformView）、多边形围栏、标记、镜头移动、定位图层。
- [`amap_location_kit`](packages/amap_location_kit)：原生高德连续/单次定位，支持逆地理地址信息。

## 仓库地址

- GitHub：<https://github.com/hutaoao/flutter_amap_kit>
- 问题反馈：<https://github.com/hutaoao/flutter_amap_kit/issues>

## 目录结构

```text
flutter_amap_kit/
├── .fvmrc                          # 固定 FVM stable 版本
├── packages/
│   ├── amap_map_kit/               # 地图插件（含 Android/iOS 原生实现、example、测试）
│   └── amap_location_kit/          # 定位插件（含 Android/iOS 原生实现、example、测试）
├── LICENSE
└── README.md
```

## 环境要求

- Flutter **3.50.2（stable）** / Dart 3.14.2，使用 FVM 管理（`.fvmrc` 固定 `stable`；作为 pub 依赖使用时最低支持 Flutter 3.27）
- 首次拉取仓库后执行一次 `fvm use stable` 生成本地 `.fvm/` SDK 软链接
- Android：Gradle 8+ / AGP 8+（兼容 AGP 9），minSdk 24
- iOS：12.0+，CocoaPods

## 原生 SDK 版本

| 平台 | 地图 | 定位 |
|---|---|---|
| Android | `com.amap.api:3dmap:10.0.600`（地图插件自动带出） | `com.amap.api:location:6.4.9`（仅用定位插件时 App 需手动添加） |
| iOS | `AMap3DMap 10.1.600` + `AMapFoundation 1.8.2` | `AMapLocation 2.11.0` + `AMapFoundation 1.8.2` |

> 说明：`3dmap` 已内置 `com.amap.api.location.*` 类，因此 `amap_location_kit` 使用 `compileOnly`，
> 避免两个包同时引入时出现 Duplicate class。只使用 `amap_location_kit` 时，需在 App 的
> `android/app/build.gradle(.kts)` 添加 `implementation("com.amap.api:location:6.4.9")`。

## 快速开始

在业务项目 `pubspec.yaml` 引入：

```yaml
dependencies:
  amap_map_kit: ^0.1.0
  amap_location_kit: ^0.1.0
```

地图示例：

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

定位示例：

```dart
final location = AmapLocationKit();
location.onLocationChanged.listen((result) {
  if (result.success) {
    // 使用 result.latitude / longitude / address
  }
});
await location.start(
  option: const AmapLocationOption(needAddress: true, locationInterval: 2000),
);
```

API Key、隐私合规声明、Android/iOS 权限配置详见各包 README：

- [packages/amap_map_kit/README.md](packages/amap_map_kit/README.md)
- [packages/amap_location_kit/README.md](packages/amap_location_kit/README.md)

## 本地开发与验证

```bash
fvm use stable

cd packages/amap_map_kit
fvm flutter pub get
fvm dart format --output=none --set-exit-if-changed .
fvm flutter analyze --no-pub
fvm flutter test --no-pub

cd ../amap_location_kit
fvm flutter pub get
fvm dart format --output=none --set-exit-if-changed .
fvm flutter analyze --no-pub
fvm flutter test --no-pub
```

发布前检查：

```bash
cd packages/amap_location_kit && fvm flutter pub publish --dry-run
cd ../amap_map_kit && fvm flutter pub publish --dry-run
```

## 发布到 pub.dev

本机先登录（Google 账号）：`fvm dart pub login`，再分别在两个包目录执行 `fvm flutter pub publish`。

完整发布流程、常见问题与接入说明见团队知识库：《自建 Flutter 高德插件与发布 pub.dev 指南》。

## 许可证

本项目代码使用 [MIT License](LICENSE)。插件依赖的高德原生 SDK 遵循高德开放平台相关许可协议；本项目与高德官方无隶属关系。
