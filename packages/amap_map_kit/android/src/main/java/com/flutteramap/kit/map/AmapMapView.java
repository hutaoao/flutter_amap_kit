package com.flutteramap.kit.map;

import android.content.Context;
import android.os.Bundle;
import android.view.View;

import androidx.annotation.NonNull;
import androidx.lifecycle.DefaultLifecycleObserver;
import androidx.lifecycle.Lifecycle;
import androidx.lifecycle.LifecycleOwner;

import com.amap.api.maps.AMap;
import com.amap.api.maps.AMapOptions;
import com.amap.api.maps.CameraUpdate;
import com.amap.api.maps.CameraUpdateFactory;
import com.amap.api.maps.MapsInitializer;
import com.amap.api.maps.TextureMapView;
import com.amap.api.maps.UiSettings;
import com.amap.api.maps.model.CameraPosition;
import com.amap.api.maps.model.LatLng;
import com.amap.api.maps.model.Marker;
import com.amap.api.maps.model.MarkerOptions;
import com.amap.api.maps.model.MyLocationStyle;
import com.amap.api.maps.model.Polygon;
import com.amap.api.maps.model.PolygonOptions;

import java.lang.reflect.Method;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;

import io.flutter.plugin.common.BinaryMessenger;
import io.flutter.plugin.common.MethodCall;
import io.flutter.plugin.common.MethodChannel;
import io.flutter.plugin.platform.PlatformView;

/** Native AMap map PlatformView. */
class AmapMapView
    implements PlatformView, MethodChannel.MethodCallHandler, DefaultLifecycleObserver {
  private final TextureMapView mapView;
  private final AMap aMap;
  private final MethodChannel channel;
  private final List<Polygon> polygons = new ArrayList<>();
  private final List<Marker> markers = new ArrayList<>();

  private boolean mapLoaded = false;
  private MethodChannel.Result pendingReadyResult;
  private boolean disposed = false;

  AmapMapView(
      Context context,
      int viewId,
      BinaryMessenger messenger,
      AmapMapKitPlugin.LifecycleProvider lifecycleProvider,
      Map<String, Object> params) {
    channel = new MethodChannel(messenger, "amap_map_kit_" + viewId);
    channel.setMethodCallHandler(this);

    applyApiKey(params.get("apiKeys"));
    applyPrivacy(context, params.get("privacyStatement"));

    List<Number> center = asNumberList(params.get("initialCenter"));
    double lat = center.size() >= 2 ? center.get(0).doubleValue() : 30.2741;
    double lng = center.size() >= 2 ? center.get(1).doubleValue() : 120.1551;
    double zoom = asDouble(params.get("initialZoom"), 15);
    boolean showMyLocation = asBool(params.get("showMyLocation"), false);
    boolean showMyLocationButton = asBool(params.get("showMyLocationButton"), true);
    boolean compassEnabled = asBool(params.get("compassEnabled"), true);

    AMapOptions options =
        new AMapOptions()
            .camera(
                new CameraPosition.Builder()
                    .target(new LatLng(lat, lng))
                    .zoom((float) zoom)
                    .build())
            .zoomControlsEnabled(false)
            .compassEnabled(compassEnabled)
            .zoomGesturesEnabled(asBool(params.get("zoomGesturesEnabled"), true))
            .scrollGesturesEnabled(asBool(params.get("scrollGesturesEnabled"), true))
            .rotateGesturesEnabled(asBool(params.get("rotateGesturesEnabled"), true))
            .tiltGesturesEnabled(asBool(params.get("tiltGesturesEnabled"), true));

    mapView = new TextureMapView(context, options);
    aMap = mapView.getMap();

    UiSettings settings = aMap.getUiSettings();
    settings.setZoomControlsEnabled(false);
    settings.setCompassEnabled(compassEnabled);
    settings.setMyLocationButtonEnabled(showMyLocationButton);
    settings.setZoomGesturesEnabled(asBool(params.get("zoomGesturesEnabled"), true));
    settings.setScrollGesturesEnabled(asBool(params.get("scrollGesturesEnabled"), true));
    settings.setRotateGesturesEnabled(asBool(params.get("rotateGesturesEnabled"), true));
    settings.setTiltGesturesEnabled(asBool(params.get("tiltGesturesEnabled"), true));

    MyLocationStyle style = new MyLocationStyle();
    style.myLocationType(MyLocationStyle.LOCATION_TYPE_FOLLOW_NO_CENTER);
    style.showMyLocation(showMyLocation);
    aMap.setMyLocationStyle(style);
    aMap.setMyLocationEnabled(showMyLocation);

    replaceOverlays(params.get("polygons"), params.get("markers"));

    aMap.setOnMapLoadedListener(
        new AMap.OnMapLoadedListener() {
          @Override
          public void onMapLoaded() {
            mapLoaded = true;
            if (pendingReadyResult != null) {
              pendingReadyResult.success(null);
              pendingReadyResult = null;
            }
          }
        });

    Lifecycle lifecycle = lifecycleProvider.getLifecycle();
    if (lifecycle != null) {
      lifecycle.addObserver(this);
    }
  }

  /** Applies the Android AMap key from creation params. */
  private void applyApiKey(Object value) {
    if (!(value instanceof Map)) {
      return;
    }
    Object key = ((Map<?, ?>) value).get("androidKey");
    if (key instanceof String && !((String) key).isEmpty()) {
      MapsInitializer.setApiKey((String) key);
    }
  }

  /** Calls AMap privacy APIs via reflection for cross-version compatibility. */
  private void applyPrivacy(Context context, Object value) {
    if (!(value instanceof Map)) {
      return;
    }
    Map<?, ?> privacy = (Map<?, ?>) value;
    try {
      if (privacy.containsKey("hasContains") && privacy.containsKey("hasShow")) {
        Method show =
            MapsInitializer.class.getMethod(
                "updatePrivacyShow", Context.class, boolean.class, boolean.class);
        show.invoke(
            null,
            context,
            asBool(privacy.get("hasContains"), false),
            asBool(privacy.get("hasShow"), false));
      }
      if (privacy.containsKey("hasAgree")) {
        Method agree =
            MapsInitializer.class.getMethod(
                "updatePrivacyAgree", Context.class, boolean.class);
        agree.invoke(null, context, asBool(privacy.get("hasAgree"), false));
      }
    } catch (Throwable ignored) {
      // Older SDK without privacy API: ignore.
    }
  }

  @Override
  public void onMethodCall(@NonNull MethodCall call, @NonNull MethodChannel.Result result) {
    switch (call.method) {
      case "waitForMap":
        if (mapLoaded) {
          result.success(null);
        } else {
          pendingReadyResult = result;
        }
        break;
      case "moveCamera":
        moveCamera(call, result);
        break;
      case "setMyLocationEnabled":
        aMap.setMyLocationEnabled(asBool(call.arguments, false));
        result.success(null);
        break;
      case "setMyLocationButtonEnabled":
        aMap.getUiSettings().setMyLocationButtonEnabled(asBool(call.arguments, true));
        result.success(null);
        break;
      case "updateOverlays":
        if (call.arguments instanceof Map) {
          Map<?, ?> args = (Map<?, ?>) call.arguments;
          replaceOverlays(args.get("polygons"), args.get("markers"));
        }
        result.success(null);
        break;
      default:
        result.notImplemented();
        break;
    }
  }

  /** Moves the camera using the arguments map from Dart. */
  private void moveCamera(MethodCall call, MethodChannel.Result result) {
    try {
      Map<?, ?> args = call.arguments instanceof Map ? (Map<?, ?>) call.arguments : null;
      if (args == null) {
        result.error("INVALID_ARGS", "moveCamera arguments required", null);
        return;
      }
      List<Number> target = asNumberList(args.get("target"));
      if (target.size() < 2) {
        result.error("INVALID_ARGS", "target must be [lat, lng]", null);
        return;
      }
      LatLng latLng = new LatLng(target.get(0).doubleValue(), target.get(1).doubleValue());
      Object zoomObj = args.get("zoom");
      CameraUpdate update;
      if (zoomObj instanceof Number) {
        update = CameraUpdateFactory.newLatLngZoom(latLng, ((Number) zoomObj).floatValue());
      } else {
        update = CameraUpdateFactory.newLatLng(latLng);
      }
      boolean animated = asBool(args.get("animated"), true);
      int duration = (int) asDouble(args.get("duration"), 300);
      if (animated) {
        aMap.animateCamera(update, duration, null);
      } else {
        aMap.moveCamera(update);
      }
      result.success(null);
    } catch (Throwable error) {
      result.error("MAP_ERROR", error.getMessage(), null);
    }
  }

  /** Replaces all polygons and markers with new data from Dart. */
  private void replaceOverlays(Object polygonsArg, Object markersArg) {
    for (Polygon polygon : polygons) {
      polygon.remove();
    }
    polygons.clear();
    for (Marker marker : markers) {
      marker.remove();
    }
    markers.clear();

    if (polygonsArg instanceof List) {
      for (Object item : (List<?>) polygonsArg) {
        if (!(item instanceof Map)) continue;
        Map<?, ?> map = (Map<?, ?>) item;
        List<LatLng> points = new ArrayList<>();
        Object rawPoints = map.get("points");
        if (rawPoints instanceof List) {
          for (Object point : (List<?>) rawPoints) {
            List<Number> list = asNumberList(point);
            if (list.size() >= 2) {
              points.add(new LatLng(list.get(0).doubleValue(), list.get(1).doubleValue()));
            }
          }
        }
        if (points.size() < 3) continue;
        PolygonOptions options =
            new PolygonOptions()
                .addAll(points)
                .usePolylineStroke(true)
                .strokeWidth((float) asDouble(map.get("strokeWidth"), 2))
                .strokeColor(asInt(map.get("strokeColor"), 0x80D21C1F))
                .fillColor(asInt(map.get("fillColor"), 0x330000FF))
                .visible(asBool(map.get("visible"), true));
        polygons.add(aMap.addPolygon(options));
      }
    }

    if (markersArg instanceof List) {
      for (Object item : (List<?>) markersArg) {
        if (!(item instanceof Map)) continue;
        Map<?, ?> map = (Map<?, ?>) item;
        List<Number> position = asNumberList(map.get("position"));
        if (position.size() < 2) continue;
        MarkerOptions options =
            new MarkerOptions()
                .position(new LatLng(position.get(0).doubleValue(), position.get(1).doubleValue()))
                .title(asString(map.get("title")))
                .snippet(asString(map.get("snippet")));
        markers.add(aMap.addMarker(options));
      }
    }
  }

  private void destroyMap() {
    if (disposed) return;
    disposed = true;
    channel.setMethodCallHandler(null);
    if (mapView != null) {
      mapView.onDestroy();
    }
  }

  @Override
  public void onCreate(@NonNull LifecycleOwner owner) {
    if (!disposed && mapView != null) mapView.onCreate(null);
  }

  @Override
  public void onResume(@NonNull LifecycleOwner owner) {
    if (!disposed && mapView != null) mapView.onResume();
  }

  @Override
  public void onPause(@NonNull LifecycleOwner owner) {
    if (!disposed && mapView != null) mapView.onPause();
  }

  @Override
  public void onDestroy(@NonNull LifecycleOwner owner) {
    destroyMap();
  }

  @NonNull
  @Override
  public View getView() {
    return mapView;
  }

  @Override
  public void dispose() {
    destroyMap();
  }

  private static boolean asBool(Object value, boolean fallback) {
    if (value instanceof Boolean) return (Boolean) value;
    if (value instanceof Number) return ((Number) value).intValue() != 0;
    if (value instanceof String) {
      String s = ((String) value).trim().toLowerCase();
      if (s.equals("true") || s.equals("1")) return true;
      if (s.equals("false") || s.equals("0")) return false;
    }
    return fallback;
  }

  private static double asDouble(Object value, double fallback) {
    if (value instanceof Number) return ((Number) value).doubleValue();
    if (value instanceof String) {
      try {
        return Double.parseDouble((String) value);
      } catch (NumberFormatException ignored) {
        return fallback;
      }
    }
    return fallback;
  }

  private static int asInt(Object value, int fallback) {
    if (value instanceof Number) return ((Number) value).intValue();
    if (value instanceof String) {
      try {
        return Integer.parseInt((String) value);
      } catch (NumberFormatException ignored) {
        return fallback;
      }
    }
    return fallback;
  }

  private static String asString(Object value) {
    return value == null ? "" : value.toString();
  }

  private static List<Number> asNumberList(Object value) {
    List<Number> result = new ArrayList<>();
    if (value instanceof List) {
      for (Object item : (List<?>) value) {
        if (item instanceof Number) {
          result.add((Number) item);
        } else if (item instanceof String) {
          try {
            result.add(Double.parseDouble((String) item));
          } catch (NumberFormatException ignored) {
            // skip invalid number
          }
        }
      }
    }
    return result;
  }
}
