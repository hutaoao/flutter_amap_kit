import 'dart:async';

import 'package:flutter/services.dart';

import 'amap_location_option.dart';
import 'amap_location_result.dart';

/// Native AMap location controller.
class AmapLocationKit {
  AmapLocationKit()
      : _pluginKey = DateTime.now().microsecondsSinceEpoch.toString();

  static const MethodChannel _channel = MethodChannel('amap_location_kit');
  static const EventChannel _eventChannel = EventChannel(
    'amap_location_kit_stream',
  );

  static final Stream<Map<Object?, Object?>> _events = _eventChannel
      .receiveBroadcastStream()
      .asBroadcastStream()
      .map<Map<Object?, Object?>>(
        (event) => event is Map
            ? Map<Object?, Object?>.from(event)
            : <Object?, Object?>{},
      );

  final String _pluginKey;

  /// Sets Android and iOS AMap API keys. Call before starting location.
  static Future<void> setApiKey({
    required String androidKey,
    required String iosKey,
  }) {
    return _channel.invokeMethod<void>('setApiKey', <String, String>{
      'android': androidKey,
      'ios': iosKey,
    });
  }

  /// Updates whether the privacy policy contains and has shown AMap's policy.
  static Future<void> updatePrivacyShow({
    required bool hasContains,
    required bool hasShow,
  }) {
    return _channel.invokeMethod<void>(
      'updatePrivacyStatement',
      <String, bool>{'hasContains': hasContains, 'hasShow': hasShow},
    );
  }

  /// Updates whether the user has agreed to AMap's privacy policy.
  static Future<void> updatePrivacyAgree(bool hasAgree) {
    return _channel.invokeMethod<void>(
      'updatePrivacyStatement',
      <String, bool>{'hasAgree': hasAgree},
    );
  }

  /// Location stream for this instance (filtered by plugin key).
  Stream<AmapLocationResult> get onLocationChanged => _events
      .where((event) => event['pluginKey'] == _pluginKey)
      .map(AmapLocationResult.fromMap);

  /// Configures options and starts location updates.
  Future<void> start(
      {AmapLocationOption option = const AmapLocationOption()}) async {
    await _channel.invokeMethod<void>('setLocationOption', <String, dynamic>{
      ...option.toMap(),
      'pluginKey': _pluginKey,
    });
    await _channel.invokeMethod<void>('startLocation', <String, dynamic>{
      'pluginKey': _pluginKey,
    });
  }

  /// Stops location updates.
  Future<void> stop() {
    return _channel.invokeMethod<void>('stopLocation', <String, dynamic>{
      'pluginKey': _pluginKey,
    });
  }

  /// Destroys the native location client. Call when done with this instance.
  Future<void> dispose() {
    return _channel.invokeMethod<void>('destroy', <String, dynamic>{
      'pluginKey': _pluginKey,
    });
  }
}
