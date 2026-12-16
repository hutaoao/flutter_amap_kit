/// Result of one AMap location callback.
class AmapLocationResult {
  const AmapLocationResult({
    required this.success,
    this.latitude = 0,
    this.longitude = 0,
    this.accuracy = 0,
    this.altitude = 0,
    this.bearing = 0,
    this.speed = 0,
    this.address = '',
    this.country = '',
    this.province = '',
    this.city = '',
    this.district = '',
    this.street = '',
    this.streetNumber = '',
    this.cityCode = '',
    this.adCode = '',
    this.description = '',
    this.locationTime = '',
    this.callbackTime = '',
    this.locationType = 0,
    this.errorCode,
    this.errorInfo = '',
  });

  factory AmapLocationResult.fromMap(Map<Object?, Object?> map) {
    final errorCode = map['errorCode'];
    final errorInfo = _asString(map['errorInfo']);
    final success = errorCode == null && errorInfo.isEmpty;
    return AmapLocationResult(
      success: success,
      latitude: _asDouble(map['latitude']),
      longitude: _asDouble(map['longitude']),
      accuracy: _asDouble(map['accuracy']),
      altitude: _asDouble(map['altitude']),
      bearing: _asDouble(map['bearing']),
      speed: _asDouble(map['speed']),
      address: _asString(map['address']),
      country: _asString(map['country']),
      province: _asString(map['province']),
      city: _asString(map['city']),
      district: _asString(map['district']),
      street: _asString(map['street']),
      streetNumber: _asString(map['streetNumber']),
      cityCode: _asString(map['cityCode']),
      adCode: _asString(map['adCode']),
      description: _asString(map['description']),
      locationTime: _asString(map['locationTime'] ?? map['locTime']),
      callbackTime: _asString(map['callbackTime']),
      locationType: _asInt(map['locationType']),
      errorCode: errorCode == null ? null : _asInt(errorCode),
      errorInfo: errorInfo,
    );
  }

  /// Whether this callback is a successful location.
  final bool success;
  final double latitude;
  final double longitude;
  final double accuracy;
  final double altitude;
  final double bearing;
  final double speed;
  final String address;
  final String country;
  final String province;
  final String city;
  final String district;
  final String street;
  final String streetNumber;
  final String cityCode;
  final String adCode;
  final String description;
  final String locationTime;
  final String callbackTime;
  final int locationType;
  final int? errorCode;
  final String errorInfo;

  static String _asString(Object? value) => value?.toString() ?? '';

  static double _asDouble(Object? value) {
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0;
    return 0;
  }

  static int _asInt(Object? value) {
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }
}
