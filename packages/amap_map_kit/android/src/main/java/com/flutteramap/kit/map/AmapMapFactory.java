package com.flutteramap.kit.map;

import android.content.Context;

import androidx.annotation.NonNull;

import java.util.HashMap;
import java.util.Map;

import io.flutter.plugin.common.BinaryMessenger;
import io.flutter.plugin.common.StandardMessageCodec;
import io.flutter.plugin.platform.PlatformView;
import io.flutter.plugin.platform.PlatformViewFactory;

/** Creates {@link AmapMapView} instances for the Flutter engine. */
class AmapMapFactory extends PlatformViewFactory {
  private final BinaryMessenger binaryMessenger;
  private final AmapMapKitPlugin.LifecycleProvider lifecycleProvider;

  AmapMapFactory(
      BinaryMessenger binaryMessenger,
      AmapMapKitPlugin.LifecycleProvider lifecycleProvider) {
    super(StandardMessageCodec.INSTANCE);
    this.binaryMessenger = binaryMessenger;
    this.lifecycleProvider = lifecycleProvider;
  }

  @NonNull
  @Override
  public PlatformView create(
      @NonNull Context context, int viewId, @NonNull Object args) {
    Map<String, Object> params = new HashMap<>();
    if (args instanceof Map) {
      for (Object key : ((Map<?, ?>) args).keySet()) {
        Object value = ((Map<?, ?>) args).get(key);
        if (key instanceof String) {
          params.put((String) key, value);
        }
      }
    }
    return new AmapMapView(
        context, viewId, binaryMessenger, lifecycleProvider, params);
  }
}
