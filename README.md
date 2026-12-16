# flutter_amap_kit

Lightweight, self-maintained Flutter plugins for AMap (高德) map and location.

This monorepo contains two independent packages ready for publishing on pub.dev:

- [`amap_map_kit`](packages/amap_map_kit): native AMap map view (PlatformView), polygons, markers and camera control.
- [`amap_location_kit`](packages/amap_location_kit): native AMap continuous/single location stream with reverse geocoding.

Both packages talk directly to the official AMap native SDKs (Android Maven / iOS CocoaPods) and avoid obsolete third-party Flutter wrappers.

## Before publishing

Replace the placeholder `homepage`, `repository`, `issue_tracker` (in each `pubspec.yaml`) and `s.homepage` / `s.author` (in each podspec) with your real repository details before running `flutter pub publish`.

See the publishing guide in the team knowledge base (`跨端知识库/Flutter核心/自建Flutter高德插件与发布pub.dev指南.md`) for the complete pub.dev release workflow.

## Requirements

- Flutter **3.50.2 (stable)** / Dart 3.14.2 via FVM (`.fvmrc` pins `stable`; minimum supported Flutter is 3.27 for pub consumers)
- Android: Gradle 8+ / AGP 8+ (works with AGP 9), minSdk 24
- iOS: 12.0+ (CocoaPods)

## Usage

Add the packages from pub.dev:

```yaml
dependencies:
  amap_map_kit: ^0.1.0
  amap_location_kit: ^0.1.0
```

See each package README for API key / privacy / permission setup.

## License

MIT
