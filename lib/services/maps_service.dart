import 'dart:math';

import 'package:google_maps_flutter/google_maps_flutter.dart';

/// Google Maps integration helper.
///
/// TODO: INSERT GOOGLE MAPS API KEY HERE — get from
/// https://console.cloud.google.com/google/maps-apis
///
/// Add to web/index.html only if not using deferred loading:
/// `<script src="https://maps.googleapis.com/maps/api/js?key=YOUR_KEY_HERE" defer></script>`
///
/// By default the web app loads Maps on demand via [ensureGoogleMapsScriptLoaded].
/// Add to android/app/src/main/AndroidManifest.xml inside `<application>`:
/// `<meta-data android:name="com.google.android.geo.API_KEY"
/// android:value="YOUR_KEY_HERE"/>`
///
/// Add to ios/Runner/AppDelegate.swift:
/// `GMSServices.provideAPIKey("YOUR_KEY_HERE")`
class MapsService {
  MapsService._();

  static const String apiKeyPlaceholder = 'YOUR_KEY_HERE';

  /// Straight-line distance in kilometres (Haversine). No API key required.
  static Future<double> calculateDistance(LatLng from, LatLng to) async {
    return _haversineKm(from.latitude, from.longitude, to.latitude, to.longitude);
  }

  static double _haversineKm(double lat1, double lon1, double lat2, double lon2) {
    const earthRadius = 6371.0;
    final dLat = _degToRad(lat2 - lat1);
    final dLon = _degToRad(lon2 - lon1);
    final a = sin(dLat / 2) * sin(dLat / 2) +
        cos(_degToRad(lat1)) *
            cos(_degToRad(lat2)) *
            sin(dLon / 2) *
            sin(dLon / 2);
    final c = 2 * atan2(sqrt(a), sqrt(1 - a));
    return earthRadius * c;
  }

  static double _degToRad(double deg) => deg * pi / 180;
}
