import 'dart:ui' show Color;

import 'package:flutter/foundation.dart';

/// Latitude/longitude pair in GCJ-02 (AMap coordinate system).
@immutable
class AmapLatLng {
  const AmapLatLng(this.latitude, this.longitude);

  final double latitude;
  final double longitude;

  /// Encodes as `[lat, lng]` for the platform channel.
  List<double> toList() => <double>[latitude, longitude];
}

/// Android/iOS API keys (created in the AMap console).
@immutable
class AmapApiKeys {
  const AmapApiKeys({required this.androidKey, required this.iosKey});

  final String androidKey;
  final String iosKey;

  Map<String, String> toMap() => <String, String>{
        'androidKey': androidKey,
        'iosKey': iosKey,
      };
}

/// AMap privacy compliance statement.
///
/// Must be declared before creating the map view; see AMap SDK privacy rules.
@immutable
class AmapPrivacyStatement {
  const AmapPrivacyStatement({
    required this.hasContains,
    required this.hasShow,
    required this.hasAgree,
  });

  final bool hasContains;
  final bool hasShow;
  final bool hasAgree;

  Map<String, bool> toMap() => <String, bool>{
        'hasContains': hasContains,
        'hasShow': hasShow,
        'hasAgree': hasAgree,
      };
}

/// Polygon overlay drawn on the map.
@immutable
class AmapPolygon {
  const AmapPolygon({
    required this.id,
    required this.points,
    this.strokeColor = const Color(0x80D21C1F),
    this.strokeWidth = 2,
    this.fillColor = const Color(0x330000FF),
    this.visible = true,
  });

  final String id;
  final List<AmapLatLng> points;
  final Color strokeColor;
  final double strokeWidth;
  final Color fillColor;
  final bool visible;

  Map<String, dynamic> toMap() => <String, dynamic>{
        'id': id,
        'points': points.map((point) => point.toList()).toList(),
        'strokeColor': strokeColor.toARGB32(),
        'strokeWidth': strokeWidth,
        'fillColor': fillColor.toARGB32(),
        'visible': visible,
      };
}

/// Default pin marker drawn on the map.
@immutable
class AmapMarker {
  const AmapMarker({
    required this.id,
    required this.position,
    this.title = '',
    this.snippet = '',
  });

  final String id;
  final AmapLatLng position;
  final String title;
  final String snippet;

  Map<String, dynamic> toMap() => <String, dynamic>{
        'id': id,
        'position': position.toList(),
        'title': title,
        'snippet': snippet,
      };
}
