package com.flutteramap.kit.location;

import android.text.TextUtils;

import com.amap.api.location.AMapLocation;

import java.text.SimpleDateFormat;
import java.util.Date;
import java.util.LinkedHashMap;
import java.util.Locale;
import java.util.Map;

/** Converts native AMapLocation into the Flutter result map. */
final class AmapLocationUtils {
  private AmapLocationUtils() {}

  static Map<String, Object> buildLocationResultMap(AMapLocation location) {
    Map<String, Object> result = new LinkedHashMap<>();
    result.put("callbackTime", formatTime(System.currentTimeMillis()));
    if (location == null) {
      result.put("errorCode", -1);
      result.put("errorInfo", "location is null");
      return result;
    }
    if (location.getErrorCode() == AMapLocation.LOCATION_SUCCESS) {
      result.put("locationTime", formatTime(location.getTime()));
      result.put("locationType", location.getLocationType());
      result.put("latitude", location.getLatitude());
      result.put("longitude", location.getLongitude());
      result.put("accuracy", location.getAccuracy());
      result.put("altitude", location.getAltitude());
      result.put("bearing", location.getBearing());
      result.put("speed", location.getSpeed());
      result.put("country", nullToEmpty(location.getCountry()));
      result.put("province", nullToEmpty(location.getProvince()));
      result.put("city", nullToEmpty(location.getCity()));
      result.put("district", nullToEmpty(location.getDistrict()));
      result.put("street", nullToEmpty(location.getStreet()));
      result.put("streetNumber", nullToEmpty(location.getStreetNum()));
      result.put("cityCode", nullToEmpty(location.getCityCode()));
      result.put("adCode", nullToEmpty(location.getAdCode()));
      result.put("address", nullToEmpty(location.getAddress()));
      result.put("description", nullToEmpty(location.getDescription()));
    } else {
      result.put("errorCode", location.getErrorCode());
      result.put("errorInfo", nullToEmpty(location.getErrorInfo()));
    }
    return result;
  }

  static Map<String, Object> errorResult(Throwable error) {
    Map<String, Object> result = new LinkedHashMap<>();
    result.put("callbackTime", formatTime(System.currentTimeMillis()));
    result.put("errorCode", -1);
    result.put("errorInfo", error == null ? "location error" : error.getMessage());
    return result;
  }

  private static String formatTime(long millis) {
    return new SimpleDateFormat("yyyy-MM-dd HH:mm:ss", Locale.CHINA).format(new Date(millis));
  }

  private static String nullToEmpty(String value) {
    return TextUtils.isEmpty(value) ? "" : value;
  }
}
