import '../../core/interfaces/weather_contracts.dart';
import '../../core/models/weather_models.dart';
import '../services/location_service.dart';
import '../services/open_meteo_service.dart';
import '../services/weather_api_alert_service.dart';
import '../services/weather_cache_service.dart';

class WeatherRepository implements WeatherRepositoryContract {
  WeatherRepository({
    WeatherCacheService? cache,
    LocationService? location,
    OpenMeteoService? forecast,
    WeatherApiAlertService? alerts,
    this.background = false,
  }) : _cache = cache ?? WeatherCacheService(),
       _forecast = forecast ?? OpenMeteoService(),
       _alerts = alerts ?? WeatherApiAlertService() {
    _location = location ?? LocationService(cache: _cache);
  }
  final WeatherCacheService _cache;
  late final LocationService _location;
  final OpenMeteoService _forecast;
  final WeatherApiAlertService _alerts;
  final bool background;

  @override
  Future<WeatherSnapshot?> loadCachedWeather() => _cache.loadSnapshot();

  @override
  Future<WeatherSnapshot> fetchLatestWeather({
    bool forceLocationRefresh = false,
  }) async {
    final coords = await _location.resolve(
      forceRefresh: forceLocationRefresh,
      background: background,
    );
    final key = await _cache.getWeatherApiKey();
    final (forecast, alerts) = await (
      _forecast.fetch(coords),
      _alerts.fetch(coords, key),
    ).wait;
    final snapshot = alerts.isEmpty
        ? forecast
        : forecast.copyWith(
            alerts: alerts,
            riskTier: RiskTier.severe,
            mood: CharacterMood.stormAlert,
          );
    await _cache.saveSnapshot(snapshot);
    return snapshot;
  }
}
