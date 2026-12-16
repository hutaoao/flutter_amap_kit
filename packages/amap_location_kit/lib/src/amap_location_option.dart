/// Location mode on Android.
enum AmapLocationMode {
  /// Low power mode.
  batterySaving,

  /// Device sensors only (bad for indoor location).
  deviceSensors,

  /// High accuracy mode (default).
  highAccuracy,
}

/// Reverse-geocode language.
enum AmapGeoLanguage { defaultLanguage, chinese, english }

/// Desired accuracy on iOS.
enum AmapDesiredAccuracy {
  best,
  bestForNavigation,
  nearestTenMeters,
  hundredMeters,
  kilometer,
  threeKilometers,
}

/// Location options passed to the native AMap location client.
class AmapLocationOption {
  const AmapLocationOption({
    this.needAddress = true,
    this.onceLocation = false,
    this.locationInterval = 2000,
    this.locationMode = AmapLocationMode.highAccuracy,
    this.geoLanguage = AmapGeoLanguage.defaultLanguage,
    this.desiredAccuracy = AmapDesiredAccuracy.best,
    this.distanceFilter = -1,
    this.pausesLocationUpdatesAutomatically = false,
  });

  /// Whether reverse geocoding (address fields) is requested.
  final bool needAddress;

  /// Single location or continuous updates.
  final bool onceLocation;

  /// Android location interval in milliseconds.
  final int locationInterval;

  /// Android location mode.
  final AmapLocationMode locationMode;

  /// Reverse geocode language.
  final AmapGeoLanguage geoLanguage;

  /// iOS desired accuracy.
  final AmapDesiredAccuracy desiredAccuracy;

  /// iOS minimum distance filter in meters; negative means no filter.
  final double distanceFilter;

  /// iOS: whether the system may pause location updates automatically.
  final bool pausesLocationUpdatesAutomatically;

  Map<String, dynamic> toMap() => <String, dynamic>{
        'locationInterval': locationInterval,
        'needAddress': needAddress,
        'locationMode': locationMode.index,
        'geoLanguage': geoLanguage.index,
        'onceLocation': onceLocation,
        'desiredAccuracy': desiredAccuracy.index,
        'distanceFilter': distanceFilter,
        'pausesLocationUpdatesAutomatically':
            pausesLocationUpdatesAutomatically,
      };
}
