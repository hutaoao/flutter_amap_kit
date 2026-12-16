import 'package:amap_location_kit/amap_location_kit.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('AmapLocationOption encodes expected map', () {
    const option = AmapLocationOption(
      needAddress: false,
      onceLocation: true,
      locationInterval: 5000,
      locationMode: AmapLocationMode.batterySaving,
      geoLanguage: AmapGeoLanguage.chinese,
      desiredAccuracy: AmapDesiredAccuracy.nearestTenMeters,
      distanceFilter: 10,
    );
    final map = option.toMap();
    expect(map['needAddress'], isFalse);
    expect(map['onceLocation'], isTrue);
    expect(map['locationInterval'], 5000);
    expect(map['locationMode'], 0);
    expect(map['geoLanguage'], 1);
    expect(map['desiredAccuracy'], 2);
    expect(map['distanceFilter'], 10);
  });

  test('AmapLocationResult parses success callback', () {
    final result = AmapLocationResult.fromMap(<Object?, Object?>{
      'latitude': '30.3245',
      'longitude': 120.0918,
      'accuracy': 12.5,
      'address': '浙江省嘉兴市',
      'city': '嘉兴市',
      'adCode': '330400',
      'callbackTime': '2026-12-16 10:00:00',
    });
    expect(result.success, isTrue);
    expect(result.latitude, 30.3245);
    expect(result.longitude, 120.0918);
    expect(result.accuracy, 12.5);
    expect(result.city, '嘉兴市');
    expect(result.adCode, '330400');
  });

  test('AmapLocationResult parses error callback', () {
    final result = AmapLocationResult.fromMap(<Object?, Object?>{
      'errorCode': -1,
      'errorInfo': 'location is null',
    });
    expect(result.success, isFalse);
    expect(result.errorCode, -1);
    expect(result.errorInfo, 'location is null');
  });
}
