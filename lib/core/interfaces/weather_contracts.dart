import '../models/persona_models.dart';
import '../models/weather_models.dart';

/// Shared service & repository interfaces.
/// FROZEN CONTRACT (Phase 0): Codex implements these; Antigravity consumes them.
abstract interface class WeatherRepositoryContract {
  /// Returns cached snapshot quickly if available, or null when empty.
  Future<WeatherSnapshot?> loadCachedWeather();

  /// Fetches fresh weather data using GPS (with fallback to cached/default coords).
  Future<WeatherSnapshot> fetchLatestWeather({bool forceLocationRefresh = false});
}

abstract interface class QuoteBankContract {
  /// Loads the persona quote bank from assets if not yet loaded.
  Future<void> ensureLoaded();

  /// Picks a context-aware line matching persona, risk tier, and mood.
  PersonaLine pickLine({
    required PersonaId personaId,
    required RiskTier riskTier,
    required CharacterMood mood,
    int? precipitationProbability,
    double? temperatureC,
  });
}

abstract interface class NotificationSchedulerContract {
  Future<void> initialize();
  Future<bool> requestPermission();
  Future<void> schedulePeriodicCheck({int intervalHours = 3});
  Future<void> cancelPeriodicCheck();
  Future<void> showTestNotification({
    required PersonaId personaId,
    required WeatherSnapshot snapshot,
  });
}

abstract interface class UserPreferencesContract {
  Future<PersonaId> getSelectedPersona();
  Future<void> setSelectedPersona(PersonaId personaId);

  Future<bool> getAlertsEnabled();
  Future<void> setAlertsEnabled(bool enabled);

  Future<bool> getSevereOverride();
  Future<void> setSevereOverride(bool enabled);

  Future<int> getAlertIntervalHours();
  Future<void> setAlertIntervalHours(int hours);

  Future<String?> getWeatherApiKey();
  Future<void> setWeatherApiKey(String? key);
}
