package com.flutteramap.kit.location;

import android.content.Context;
import android.os.Handler;
import android.os.Looper;

import com.amap.api.location.AMapLocation;
import com.amap.api.location.AMapLocationClient;
import com.amap.api.location.AMapLocationClientOption;
import com.amap.api.location.AMapLocationListener;

import java.util.Map;

import io.flutter.plugin.common.EventChannel;

/** Wraps a single native AMapLocationClient and forwards results to Flutter. */
class AmapLocationClientImpl implements AMapLocationListener {
  private final Context context;
  private final String pluginKey;
  private EventChannel.EventSink eventSink;
  private AMapLocationClient client;
  private AMapLocationClientOption option = new AMapLocationClientOption();
  private final Handler mainHandler = new Handler(Looper.getMainLooper());

  AmapLocationClientImpl(Context context, String pluginKey, EventChannel.EventSink sink) {
    this.context = context;
    this.pluginKey = pluginKey;
    this.eventSink = sink;
  }

  /** Updates the event sink (may be attached after the client is created). */
  void setEventSink(EventChannel.EventSink sink) {
    eventSink = sink;
  }

  /** Starts location updates, creating the native client lazily. */
  void startLocation() {
    try {
      if (client == null) {
        client = new AMapLocationClient(context);
      }
      client.setLocationOption(option);
      client.setLocationListener(this);
      client.startLocation();
    } catch (Throwable error) {
      postResult(AmapLocationUtils.errorResult(error));
    }
  }

  /** Stops location updates. */
  void stopLocation() {
    if (client != null) {
      client.stopLocation();
    }
  }

  /** Destroys the native client. */
  void destroy() {
    if (client != null) {
      client.onDestroy();
      client = null;
    }
  }

  @Override
  public void onLocationChanged(AMapLocation location) {
    Map<String, Object> result = AmapLocationUtils.buildLocationResultMap(location);
    result.put("pluginKey", pluginKey);
    postResult(result);
  }

  private void postResult(final Map<String, Object> result) {
    mainHandler.post(
        new Runnable() {
          @Override
          public void run() {
            if (eventSink != null) {
              eventSink.success(result);
            }
          }
        });
  }

  /** Applies location options sent from Dart. */
  void setLocationOption(Map<?, ?> args) {
    if (args == null) return;
    if (option == null) option = new AMapLocationClientOption();
    Object interval = args.get("locationInterval");
    if (interval instanceof Number) {
      option.setInterval(((Number) interval).longValue());
    }
    if (args.containsKey("needAddress")) {
      option.setNeedAddress(asBool(args.get("needAddress"), true));
    }
    if (args.containsKey("onceLocation")) {
      option.setOnceLocation(asBool(args.get("onceLocation"), false));
    }
    Object mode = args.get("locationMode");
    if (mode instanceof Number) {
      try {
        option.setLocationMode(
            AMapLocationClientOption.AMapLocationMode.values()[((Number) mode).intValue()]);
      } catch (Throwable ignored) {
        // invalid enum index
      }
    }
    Object language = args.get("geoLanguage");
    if (language instanceof Number) {
      try {
        option.setGeoLanguage(
            AMapLocationClientOption.GeoLanguage.values()[((Number) language).intValue()]);
      } catch (Throwable ignored) {
        // invalid enum index
      }
    }
    if (client != null) {
      client.setLocationOption(option);
    }
  }

  private static boolean asBool(Object value, boolean fallback) {
    if (value instanceof Boolean) return (Boolean) value;
    if (value instanceof Number) return ((Number) value).intValue() != 0;
    if (value instanceof String) return "true".equalsIgnoreCase((String) value) || "1".equals(value);
    return fallback;
  }
}
