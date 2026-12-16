import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'amap_map_controller.dart';
import 'amap_map_models.dart';

/// Native AMap map widget (Android `TextureMapView` / iOS `MAMapView`).
///
/// The widget is declarative: pass [polygons] and [markers] and call
/// [setState] to update them. Use [onMapCreated] to obtain an
/// [AmapMapController] for camera control.
class AmapMapView extends StatefulWidget {
  const AmapMapView({
    super.key,
    required this.apiKeys,
    required this.privacyStatement,
    this.initialCenter = const AmapLatLng(30.2741, 120.1551),
    this.initialZoom = 15,
    this.showMyLocation = false,
    this.showMyLocationButton = true,
    this.compassEnabled = true,
    this.zoomGesturesEnabled = true,
    this.scrollGesturesEnabled = true,
    this.rotateGesturesEnabled = true,
    this.tiltGesturesEnabled = true,
    this.polygons = const <AmapPolygon>[],
    this.markers = const <AmapMarker>[],
    this.onMapCreated,
  });

  final AmapApiKeys apiKeys;
  final AmapPrivacyStatement privacyStatement;
  final AmapLatLng initialCenter;
  final double initialZoom;
  final bool showMyLocation;
  final bool showMyLocationButton;
  final bool compassEnabled;
  final bool zoomGesturesEnabled;
  final bool scrollGesturesEnabled;
  final bool rotateGesturesEnabled;
  final bool tiltGesturesEnabled;
  final List<AmapPolygon> polygons;
  final List<AmapMarker> markers;

  /// Called once the native map has finished loading.
  final ValueChanged<AmapMapController>? onMapCreated;

  @override
  State<AmapMapView> createState() => _AmapMapViewState();
}

class _AmapMapViewState extends State<AmapMapView> {
  static const String _viewType = 'amap_map_kit_view';

  MethodChannel? _channel;

  /// Builds platform view creation params (Android and iOS share the shape).
  Map<String, dynamic> _creationParams() {
    return <String, dynamic>{
      'apiKeys': widget.apiKeys.toMap(),
      'privacyStatement': widget.privacyStatement.toMap(),
      'initialCenter': widget.initialCenter.toList(),
      'initialZoom': widget.initialZoom,
      'showMyLocation': widget.showMyLocation,
      'showMyLocationButton': widget.showMyLocationButton,
      'compassEnabled': widget.compassEnabled,
      'zoomGesturesEnabled': widget.zoomGesturesEnabled,
      'scrollGesturesEnabled': widget.scrollGesturesEnabled,
      'rotateGesturesEnabled': widget.rotateGesturesEnabled,
      'tiltGesturesEnabled': widget.tiltGesturesEnabled,
      'polygons': widget.polygons.map((item) => item.toMap()).toList(),
      'markers': widget.markers.map((item) => item.toMap()).toList(),
    };
  }

  /// Creates the per-view method channel and notifies [AmapMapView.onMapCreated].
  void _onPlatformViewCreated(int id) {
    final channel = MethodChannel('amap_map_kit_$id');
    channel.setMethodCallHandler(_handleMethodCall);
    _channel = channel;
    final controller = AmapMapController.internal(channel);
    unawaited(_waitForMapAndNotify(channel, controller));
  }

  /// Waits for the native map to load; resolves after a 5 second timeout.
  Future<void> _waitForMapAndNotify(
    MethodChannel channel,
    AmapMapController controller,
  ) async {
    try {
      await channel.invokeMethod<void>('waitForMap').timeout(
            const Duration(seconds: 5),
          );
    } on Object {
      // Invalid key or network issue: still expose controller; native calls
      // will succeed later or return an error.
    }
    if (!mounted) return;
    widget.onMapCreated?.call(controller);
  }

  /// Handles callbacks initiated from native (currently unused, reserved).
  Future<Object?> _handleMethodCall(MethodCall call) async {
    return null;
  }

  /// Pushes updated overlay/property changes to the native view.
  @override
  void didUpdateWidget(AmapMapView oldWidget) {
    super.didUpdateWidget(oldWidget);
    final channel = _channel;
    if (channel == null) return;
    if (!identical(oldWidget.polygons, widget.polygons) ||
        !identical(oldWidget.markers, widget.markers)) {
      unawaited(
        channel.invokeMethod<void>('updateOverlays', <String, dynamic>{
          'polygons': widget.polygons.map((item) => item.toMap()).toList(),
          'markers': widget.markers.map((item) => item.toMap()).toList(),
        }),
      );
    }
    if (oldWidget.showMyLocation != widget.showMyLocation) {
      unawaited(
        channel.invokeMethod<void>(
          'setMyLocationEnabled',
          widget.showMyLocation,
        ),
      );
    }
    if (oldWidget.showMyLocationButton != widget.showMyLocationButton) {
      unawaited(
        channel.invokeMethod<void>(
          'setMyLocationButtonEnabled',
          widget.showMyLocationButton,
        ),
      );
    }
  }

  /// Releases the per-view channel handler.
  @override
  void dispose() {
    _channel?.setMethodCallHandler(null);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (kIsWeb) {
      return const Center(child: Text('AMap is not supported on the web.'));
    }
    final params = _creationParams();
    if (Platform.isAndroid) {
      return AndroidView(
        viewType: _viewType,
        onPlatformViewCreated: _onPlatformViewCreated,
        creationParams: params,
        creationParamsCodec: const StandardMessageCodec(),
        layoutDirection: Directionality.of(context),
      );
    }
    if (Platform.isIOS) {
      return UiKitView(
        viewType: _viewType,
        onPlatformViewCreated: _onPlatformViewCreated,
        creationParams: params,
        creationParamsCodec: const StandardMessageCodec(),
        layoutDirection: Directionality.of(context),
      );
    }
    return const Center(child: Text('AMap is not supported on this platform.'));
  }
}
