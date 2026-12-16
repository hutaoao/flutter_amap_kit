package com.flutteramap.kit.location;

import android.content.Context;
import android.text.TextUtils;

import com.amap.api.location.AMapLocationClient;

import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;

import io.flutter.embedding.engine.plugins.FlutterPlugin;
import io.flutter.plugin.common.EventChannel;
import io.flutter.plugin.common.MethodCall;
import io.flutter.plugin.common.MethodChannel;
import io.flutter.plugin.common.MethodChannel.MethodCallHandler;
import io.flutter.plugin.common.MethodChannel.Result;

/** Native AMap location plugin entry. */
public class AmapLocationKitPlugin
    implements FlutterPlugin, MethodCallHandler, EventChannel.StreamHandler {
  private static final String CHANNEL_METHOD = "amap_location_kit";
  private static final String CHANNEL_STREAM = "amap_location_kit_stream";

  private Context context;
  private EventChannel.EventSink eventSink;
  private final Map<String, AmapLocationClientImpl> clients =
      new ConcurrentHashMap<String, AmapLocationClientImpl>(4);

  @Override
  public void onMethodCall(MethodCall call, Result result) {
    Map<?, ?> args = call.arguments instanceof Map ? (Map<?, ?>) call.arguments : null;
    switch (call.method) {
      case "updatePrivacyStatement":
        updatePrivacyStatement(args);
        result.success(null);
        break;
      case "setApiKey":
        setApiKey(args);
        result.success(null);
        break;
      case "setLocationOption":
        AmapLocationClientImpl optionClient = getClient(args);
        if (optionClient != null) optionClient.setLocationOption(args);
        result.success(null);
        break;
      case "startLocation":
        AmapLocationClientImpl startClient = getClient(args);
        if (startClient != null) startClient.startLocation();
        result.success(null);
        break;
      case "stopLocation":
        AmapLocationClientImpl stopClient = getClient(args);
        if (stopClient != null) stopClient.stopLocation();
        result.success(null);
        break;
      case "destroy":
        destroyClient(args);
        result.success(null);
        break;
      default:
        result.notImplemented();
        break;
    }
  }

  @Override
  public void onListen(Object arguments, EventChannel.EventSink sink) {
    eventSink = sink;
    for (AmapLocationClientImpl client : clients.values()) {
      client.setEventSink(sink);
    }
  }

  @Override
  public void onCancel(Object arguments) {
    eventSink = null;
    for (AmapLocationClientImpl client : clients.values()) {
      client.stopLocation();
    }
  }

  @Override
  public void onAttachedToEngine(FlutterPluginBinding binding) {
    if (context != null) return;
    context = binding.getApplicationContext();
    new MethodChannel(binding.getBinaryMessenger(), CHANNEL_METHOD)
        .setMethodCallHandler(this);
    new EventChannel(binding.getBinaryMessenger(), CHANNEL_STREAM)
        .setStreamHandler(this);
  }

  @Override
  public void onDetachedFromEngine(FlutterPluginBinding binding) {
    for (AmapLocationClientImpl client : clients.values()) {
      client.destroy();
    }
    clients.clear();
  }

  /** Applies the Android AMap location key. */
  private void setApiKey(Map<?, ?> args) {
    if (args == null) return;
    Object key = args.get("android");
    if (key instanceof String && !TextUtils.isEmpty((String) key)) {
      AMapLocationClient.setApiKey((String) key);
    }
  }

  /** Applies privacy compliance flags before location client creation. */
  private void updatePrivacyStatement(Map<?, ?> args) {
    if (args == null || context == null) return;
    try {
      if (args.containsKey("hasContains") && args.containsKey("hasShow")) {
        boolean hasContains = asBool(args.get("hasContains"));
        boolean hasShow = asBool(args.get("hasShow"));
        AMapLocationClient.updatePrivacyShow(context, hasContains, hasShow);
      }
      if (args.containsKey("hasAgree")) {
        AMapLocationClient.updatePrivacyAgree(context, asBool(args.get("hasAgree")));
      }
    } catch (Throwable ignored) {
      // Older SDK without privacy API.
    }
  }

  private AmapLocationClientImpl getClient(Map<?, ?> args) {
    String key = pluginKey(args);
    if (TextUtils.isEmpty(key)) return null;
    AmapLocationClientImpl client = clients.get(key);
    if (client == null) {
      client = new AmapLocationClientImpl(context, key, eventSink);
      clients.put(key, client);
    } else {
      client.setEventSink(eventSink);
    }
    return client;
  }

  private void destroyClient(Map<?, ?> args) {
    String key = pluginKey(args);
    if (TextUtils.isEmpty(key)) return;
    AmapLocationClientImpl client = clients.remove(key);
    if (client != null) client.destroy();
  }

  private String pluginKey(Map<?, ?> args) {
    if (args == null) return null;
    Object key = args.get("pluginKey");
    return key instanceof String ? (String) key : null;
  }

  private static boolean asBool(Object value) {
    if (value instanceof Boolean) return (Boolean) value;
    if (value instanceof Number) return ((Number) value).intValue() != 0;
    if (value instanceof String) return "true".equalsIgnoreCase((String) value) || "1".equals(value);
    return false;
  }
}
