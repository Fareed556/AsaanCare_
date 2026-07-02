import 'dart:math';
import 'package:geolocator/geolocator.dart';

class CityLocation {
  const CityLocation({
    required this.name,
    required this.lat,
    required this.lng,
  });

  final String name;
  final double lat;
  final double lng;
}

class LocationResult {
  const LocationResult({
    required this.cityName,
    required this.isGpsEnabled,
    required this.isManual,
  });

  final String cityName;
  final bool isGpsEnabled;
  final bool isManual;
}

class LocationService {
  LocationService._();
  static final LocationService instance = LocationService._();

  static const String fallbackCity = 'Lahore, Pakistan';

  static const List<CityLocation> pakistanCities = [
    CityLocation(name: 'Lahore', lat: 31.5204, lng: 74.3587),
    CityLocation(name: 'Karachi', lat: 24.8607, lng: 67.0011),
    CityLocation(name: 'Larkana', lat: 27.5586, lng: 68.2120),
    CityLocation(name: 'Shikarpur', lat: 27.9556, lng: 68.6382),
    CityLocation(name: 'Sukkur', lat: 27.7052, lng: 68.8574),
    CityLocation(name: 'Hyderabad', lat: 25.3960, lng: 68.3578),
  ];

  String? _manualCity;

  String get displayCity {
    if (_manualCity != null) return '$_manualCity, Pakistan';
    return fallbackCity;
  }

  void setManualCity(String city) {
    _manualCity = city;
  }

  void clearManualCity() {
    _manualCity = null;
  }

  Future<LocationResult> useCurrentLocation() async {
    _manualCity = null;
    return detectNearestCity();
  }

  Future<LocationResult> detectNearestCity() async {
    if (_manualCity != null) {
      return LocationResult(
        cityName: '$_manualCity, Pakistan',
        isGpsEnabled: false,
        isManual: true,
      );
    }

    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        return const LocationResult(
          cityName: fallbackCity,
          isGpsEnabled: false,
          isManual: false,
        );
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return const LocationResult(
          cityName: fallbackCity,
          isGpsEnabled: false,
          isManual: false,
        );
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 8),
        ),
      );

      final nearest = _nearestCity(position.latitude, position.longitude);
      return LocationResult(
        cityName: '${nearest.name}, Pakistan',
        isGpsEnabled: true,
        isManual: false,
      );
    } catch (_) {
      return const LocationResult(
        cityName: fallbackCity,
        isGpsEnabled: false,
        isManual: false,
      );
    }
  }

  CityLocation _nearestCity(double lat, double lng) {
    CityLocation nearest = pakistanCities.first;
    var minDistance = double.infinity;

    for (final city in pakistanCities) {
      final distance = _haversineKm(lat, lng, city.lat, city.lng);
      if (distance < minDistance) {
        minDistance = distance;
        nearest = city;
      }
    }
    return nearest;
  }

  double _haversineKm(double lat1, double lon1, double lat2, double lon2) {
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

  double _degToRad(double deg) => deg * pi / 180;
}
