import 'package:geolocator/geolocator.dart';

import '../../core/constants/app_constants.dart';
import '../../core/models/weather_models.dart';
import 'weather_cache_service.dart';

class LocationService {
  LocationService({WeatherCacheService? cache})
    : _cache = cache ?? WeatherCacheService();
  final WeatherCacheService _cache;
  static const fallback = Coordinates(
    latitude: AppConstants.defaultLatitude,
    longitude: AppConstants.defaultLongitude,
    label: AppConstants.defaultLocationLabel,
  );

  Future<Coordinates> resolve({
    bool forceRefresh = false,
    bool background = false,
  }) async {
    final cached = await _cache.loadCoordinates();
    if (background) return cached ?? fallback;
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        return cached ?? fallback;
      }
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied &&
          (forceRefresh || cached == null)) {
        permission = await Geolocator.requestPermission();
      }
      if (permission != LocationPermission.always &&
          permission != LocationPermission.whileInUse) {
        return cached ?? fallback;
      }
      const settings = LocationSettings(
        accuracy: LocationAccuracy.low,
        timeLimit: Duration(seconds: 5),
      );
      final position = await Geolocator.getCurrentPosition(
        locationSettings: settings,
      );
      final coords = Coordinates(
        latitude: position.latitude,
        longitude: position.longitude,
        label: 'Current location',
      );
      await _cache.saveCoordinates(coords);
      return coords;
    } on Exception {
      return cached ?? fallback;
    }
  }
}
