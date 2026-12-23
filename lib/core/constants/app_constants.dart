/// Shared app constants and thresholds.
/// FROZEN CONTRACT (Phase 0): Do not modify without coordinating both tracks.
abstract final class AppConstants {
  static const String appName = 'SkepWeather';

  // Open-Meteo endpoint (no API key needed)
  static const String openMeteoBaseUrl =
      'https://api.open-meteo.com/v1/forecast';

  // WeatherAPI.com alerts endpoint (optional user key)
  static const String weatherApiBaseUrl =
      'https://api.weatherapi.com/v1/forecast.json';

  // Asset paths
  static const String quotesJsonPath = 'assets/data/quotes.json';

  // Risk Engine thresholds
  static const int uncertainRainThreshold = 40;
  static const int severeRainThreshold = 75;
  static const double uncertainWindGustKph = 35.0;
  static const double severeWindGustKph = 55.0;
  static const double hotTempThresholdC = 32.0;
  static const double coldTempThresholdC = 14.0;
  static const List<int> thunderstormWmoCodes = [95, 96, 99];

  // Fallback coordinates (Mumbai) if device has no GPS fix or cache yet
  static const double defaultLatitude = 19.0760;
  static const double defaultLongitude = 72.8777;
  static const String defaultLocationLabel = 'Mumbai';

  // Cache / SharedPreferences keys
  static const String keyCachedSnapshot = 'skep_cached_snapshot';
  static const String keyCachedCoordinates = 'skep_cached_coordinates';
  static const String keySelectedPersona = 'skep_selected_persona';
  static const String keyAlertsEnabled = 'skep_alerts_enabled';
  static const String keySevereOverride = 'skep_severe_override';
  static const String keyAlertIntervalHours = 'skep_alert_interval_hours';
  static const String keyWeatherApiKey = 'skep_weather_api_key';
  static const String keyLastNotifiedTier = 'skep_last_notified_tier';
  static const String keyLastNotifiedTimestamp = 'skep_last_notified_ts';

  // Background worker & notifications
  static const String weatherWorkerUniqueName = 'skep_weather_periodic_check';
  static const String weatherWorkerTaskName = 'skep_weather_fetch_task';
  static const int defaultAlertIntervalHours = 3;
  static const String notificationChannelId = 'skep_weather_alerts';
  static const String notificationChannelName = 'Forecast & Persona Alerts';
  static const String notificationChannelDescription =
      'Probability-first weather updates and severe storm warnings.';
}
