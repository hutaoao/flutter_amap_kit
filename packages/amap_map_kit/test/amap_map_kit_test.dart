import 'dart:ui' show Color;

import 'package:flutter_test/flutter_test.dart';
import 'package:amap_map_kit/amap_map_kit.dart';

void main() {
  test('AmapPolygon encodes points and colors', () {
    const polygon = AmapPolygon(
      id: 'fence-1',
      points: <AmapLatLng>[
        AmapLatLng(30.1, 120.1),
        AmapLatLng(30.2, 120.2),
        AmapLatLng(30.3, 120.3),
      ],
      strokeColor: Color(0xFF112233),
      strokeWidth: 3,
      fillColor: Color(0x44112233),
      visible: false,
    );
    final map = polygon.toMap();
    expect(map['id'], 'fence-1');
    expect(map['points'], <List<double>>[
      <double>[30.1, 120.1],
      <double>[30.2, 120.2],
      <double>[30.3, 120.3],
    ]);
    expect(map['strokeColor'], 0xFF112233);
    expect(map['strokeWidth'], 3);
    expect(map['fillColor'], 0x44112233);
    expect(map['visible'], isFalse);
  });

  test('AmapMarker and AmapApiKeys encode expected maps', () {
    const marker = AmapMarker(
      id: 'm1',
      position: AmapLatLng(30.3, 120.1),
      title: 'Pile 1',
      snippet: 'Detail',
    );
    final markerMap = marker.toMap();
    expect(markerMap['id'], 'm1');
    expect(markerMap['position'], <double>[30.3, 120.1]);
    expect(markerMap['title'], 'Pile 1');
    expect(markerMap['snippet'], 'Detail');

    const keys = AmapApiKeys(androidKey: 'android', iosKey: 'ios');
    expect(keys.toMap(), <String, String>{
      'androidKey': 'android',
      'iosKey': 'ios',
    });
  });

  test('AmapPrivacyStatement encodes flags', () {
    const privacy = AmapPrivacyStatement(
      hasContains: true,
      hasShow: true,
      hasAgree: false,
    );
    expect(privacy.toMap(), <String, bool>{
      'hasContains': true,
      'hasShow': true,
      'hasAgree': false,
    });
  });
}
