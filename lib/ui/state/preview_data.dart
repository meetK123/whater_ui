import '../../core/interfaces/weather_contracts.dart';
import '../../core/models/persona_models.dart';
import '../../core/models/weather_models.dart';

/// Built-in preview repository & quote bank strictly for UI development and tests
/// until Codex's data/domain/background track is plugged in.
class PreviewWeatherRepository implements WeatherRepositoryContract {
  @override
  Future<WeatherSnapshot?> loadCachedWeather() async => _buildSampleSnapshot();

  @override
  Future<WeatherSnapshot> fetchLatestWeather({
    bool forceLocationRefresh = false,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    return _buildSampleSnapshot();
  }

  static WeatherSnapshot _buildSampleSnapshot() {
    final now = DateTime.now();
    final base = DateTime(now.year, now.month, now.day, now.hour);

    final hourly = List<HourlyForecast>.generate(12, (i) {
      final probs = [25, 32, 48, 62, 70, 82, 76, 54, 38, 22, 18, 12];
      final temps = [29.0, 29.5, 28.0, 26.5, 25.0, 24.0, 24.2, 25.0, 25.8, 24.5, 23.0, 22.0];
      final gusts = [18.0, 22.0, 30.0, 39.0, 46.0, 61.0, 52.0, 36.0, 24.0, 16.0, 14.0, 12.0];
      final prob = probs[i];
      final gust = gusts[i];
      final tier = (prob >= 75 || gust >= 55)
          ? RiskTier.severe
          : (prob >= 40 || gust >= 35)
              ? RiskTier.uncertain
              : RiskTier.chill;
      final mood = tier == RiskTier.severe
          ? CharacterMood.stormAlert
          : prob >= 40
              ? CharacterMood.umbrellaReady
              : gust >= 30
                  ? CharacterMood.windBlown
                  : temps[i] >= 32
                      ? CharacterMood.sweating
                      : CharacterMood.sunnyChill;

      return HourlyForecast(
        time: base.add(Duration(hours: i)),
        temperatureC: temps[i],
        feelsLikeC: temps[i] + (prob >= 50 ? 2 : 1),
        precipitationProbability: prob,
        windSpeedKph: (gust * 0.6).roundToDouble(),
        windGustsKph: gust,
        uvIndex: (i < 5) ? (6.5 - i * 0.8) : 0.0,
        weatherCode: tier == RiskTier.severe ? 95 : (prob >= 40 ? 61 : 2),
        riskTier: tier,
        mood: mood,
      );
    });

    final current = hourly[3]; // Start on a juicy "Uncertain" 62% preview slot
    return WeatherSnapshot(
      locationLabel: 'Mumbai',
      latitude: 19.0760,
      longitude: 72.8777,
      fetchedAt: now,
      currentTempC: current.temperatureC,
      currentFeelsLikeC: current.feelsLikeC,
      currentPrecipProbability: current.precipitationProbability,
      currentWindKph: current.windSpeedKph,
      currentWindGustKph: current.windGustsKph,
      currentUvIndex: current.uvIndex,
      currentWeatherCode: current.weatherCode,
      riskTier: current.riskTier,
      mood: current.mood,
      hourly: hourly,
      isFromCache: true,
    );
  }
}

class PreviewQuoteBank implements QuoteBankContract {
  @override
  Future<void> ensureLoaded() async {}

  @override
  PersonaLine pickLine({
    required PersonaId personaId,
    required RiskTier riskTier,
    required CharacterMood mood,
    int? precipitationProbability,
    double? temperatureC,
  }) {
    final p = precipitationProbability ?? 50;
    final t = (temperatureC ?? 27).round();

    if (riskTier == RiskTier.severe) {
      return switch (personaId) {
        PersonaId.sarcasticBestFriend => PersonaLine(
            personaId: personaId,
            tier: riskTier,
            mood: mood,
            headline: 'OKAY, JOKES ASIDE',
            text:
                '$p% storm odds with nasty gusts. Cancel the heroic outdoor walk and stay inside.',
          ),
        PersonaId.dramaticNewsAnchor => PersonaLine(
            personaId: personaId,
            tier: riskTier,
            mood: mood,
            headline: 'BREAKING STORM WATCH',
            text:
                'Heavy wind gusts and a $p% storm threat are closing in. Secure loose balconies and stay indoors.',
          ),
        PersonaId.desiUncle => PersonaLine(
            personaId: personaId,
            tier: riskTier,
            mood: mood,
            headline: 'LISTEN TO ME NOW',
            text:
                'Enough bravery today. Storm is coming ($p%). Sit at home with chai and charge your phone.',
          ),
      };
    }

    if (riskTier == RiskTier.uncertain) {
      return switch (personaId) {
        PersonaId.sarcasticBestFriend => PersonaLine(
            personaId: personaId,
            tier: riskTier,
            mood: mood,
            headline: 'SCHRÖDINGER\'S RAIN',
            text:
                '$p% chance the sky ruins your evening plans. Might pour, might ghost you. Bring an umbrella.',
          ),
        PersonaId.dramaticNewsAnchor => PersonaLine(
            personaId: personaId,
            tier: riskTier,
            mood: mood,
            headline: 'DEVELOPING SITUATION',
            text:
                'Sources report a $p% probability of drizzle threatening your shoes at $t°C. Panic accordingly.',
          ),
        PersonaId.desiUncle => PersonaLine(
            personaId: personaId,
            tier: riskTier,
            mood: mood,
            headline: 'TAKE THE UMBRELLA',
            text:
                '$p% rain chance. Don\'t act smart and leave without an umbrella—then blame me when you get drenched.',
          ),
      };
    }

    return switch (personaId) {
      PersonaId.sarcasticBestFriend => PersonaLine(
          personaId: personaId,
          tier: riskTier,
          mood: mood,
          headline: 'MOSTLY HARMLESS',
          text:
              '$t°C and only $p% chance of rain. Shockingly decent weather. Enjoy it before it remembers its mood swings.',
        ),
      PersonaId.dramaticNewsAnchor => PersonaLine(
          personaId: personaId,
          tier: riskTier,
          mood: mood,
          headline: 'RARE CALM ALERT',
          text:
              'Unprecedented news: skies remain suspiciously calm at $t°C ($p% rain). Citizens cautiously optimistic.',
        ),
      PersonaId.desiUncle => PersonaLine(
          personaId: personaId,
          tier: riskTier,
          mood: mood,
          headline: 'GOOD DAY, STILL BE SMART',
          text:
              '$t°C and peaceful ($p% rain). Good for a walk, just carry water and don\'t drink too much ice.',
        ),
    };
  }
}

class PreviewPreferences implements UserPreferencesContract {
  PersonaId _persona = PersonaId.sarcasticBestFriend;
  bool _alertsEnabled = true;
  bool _severeOverride = true;
  int _intervalHours = 3;
  String? _apiKey;

  @override
  Future<PersonaId> getSelectedPersona() async => _persona;
  @override
  Future<void> setSelectedPersona(PersonaId personaId) async =>
      _persona = personaId;

  @override
  Future<bool> getAlertsEnabled() async => _alertsEnabled;
  @override
  Future<void> setAlertsEnabled(bool enabled) async => _alertsEnabled = enabled;

  @override
  Future<bool> getSevereOverride() async => _severeOverride;
  @override
  Future<void> setSevereOverride(bool enabled) async =>
      _severeOverride = enabled;

  @override
  Future<int> getAlertIntervalHours() async => _intervalHours;
  @override
  Future<void> setAlertIntervalHours(int hours) async => _intervalHours = hours;

  @override
  Future<String?> getWeatherApiKey() async => _apiKey;
  @override
  Future<void> setWeatherApiKey(String? key) async => _apiKey = key;
}

class PreviewNotificationScheduler implements NotificationSchedulerContract {
  @override
  Future<void> initialize() async {}
  @override
  Future<bool> requestPermission() async => true;
  @override
  Future<void> schedulePeriodicCheck({int intervalHours = 3}) async {}
  @override
  Future<void> cancelPeriodicCheck() async {}
  @override
  Future<void> showTestNotification({
    required PersonaId personaId,
    required WeatherSnapshot snapshot,
  }) async {}
}
