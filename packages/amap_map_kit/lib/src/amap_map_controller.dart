import 'package:flutter/services.dart';

import 'amap_map_models.dart';

/// Controls an [AmapMapView] created on the native side.
class AmapMapController {
  AmapMapController.internal(this._channel);

  final MethodChannel _channel;

  /// Moves the camera to [target], optionally changing [zoom].
  ///
  /// [durationMs] is only used when [animated] is true.
  Future<void> moveCamera({
    required AmapLatLng target,
    double? zoom,
    bool animated = true,
    int durationMs = 300,
  }) {
    return _channel.invokeMethod<void>('moveCamera', <String, dynamic>{
      'target': target.toList(),
      'zoom': zoom,
      'animated': animated,
      'duration': durationMs,
    });
  }

  /// Enables or disables the AMap "my location" blue dot layer.
  Future<void> setMyLocationEnabled(bool enabled) {
    return _channel.invokeMethod<void>('setMyLocationEnabled', enabled);
  }
}
