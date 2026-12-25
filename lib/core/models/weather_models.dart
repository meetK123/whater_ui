/// Shared immutable weather data models.
/// FROZEN CONTRACT (Phase 0): Do not modify without coordinating both tracks.
enum RiskTier {
  chill,
  uncertain,
  severe;

  String get label {
    switch (this) {
      case RiskTier.chill:
        return 'Chill';
      case RiskTier.uncertain:
        return 'Uncertain';
      case RiskTier.severe:
        return 'Storm Watch';
    }
  }

  static RiskTier fromName(String? value) {
    return RiskTier.values.firstWhere(
      (e) => e.name == value,
      orElse: () => RiskTier.chill,
    );
  }
}

enum CharacterMood {
  sunnyChill,
  sweating,
  shivering,
  umbrellaReady,
  windBlown,
  stormAlert;

  static CharacterMood fromName(String? value) {
    return CharacterMood.values.firstWhere(
      (e) => e.name == value,
      orElse: () => CharacterMood.sunnyChill,
    );
  }
}

class Coordinates {
  const Coordinates({
    required this.latitude,
    required this.longitude,
    this.label,
  });

  final double latitude;
  final double longitude;
  final String? label;

  Map<String, dynamic> toJson() => {
    'latitude': latitude,
    'longitude': longitude,
    'label': label,
  };

  factory Coordinates.fromJson(Map<String, dynamic> json) {
    return Coordinates(
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      label: json['label'] as String?,
    );
  }
}

class WeatherAlert {
  const WeatherAlert({
    required this.id,
    required this.title,
    required this.description,
    required this.severity,
    this.expiresAt,
    this.source = 'WeatherAPI',
  });

  final String id;
  final String title;
  final String description;
  final String severity;
  final DateTime? expiresAt;
  final String source;

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'description': description,
    'severity': severity,
    'expiresAt': expiresAt?.toIso8601String(),
    'source': source,
  };

  factory WeatherAlert.fromJson(Map<String, dynamic> json) {
    return WeatherAlert(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? 'Weather Alert',
      description: json['description'] as String? ?? '',
      severity: json['severity'] as String? ?? 'moderate',
      expiresAt: json['expiresAt'] != null
          ? DateTime.tryParse(json['expiresAt'] as String)
          : null,
      source: json['source'] as String? ?? 'WeatherAPI',
    );
  }
}

class HourlyForecast {
  const HourlyForecast({
    required this.time,
    required this.temperatureC,
    required this.feelsLikeC,
    required this.precipitationProbability,
    required this.windSpeedKph,
    required this.windGustsKph,
    required this.uvIndex,
    this.humidity,
    this.visibilityKm,
    this.cloudCover,
    this.precipitationMm,
    required this.weatherCode,
    required this.riskTier,
    required this.mood,
  });

  final DateTime time;
  final double temperatureC;
  final double feelsLikeC;
  final int precipitationProbability; // 0..100
  final double windSpeedKph;
  final double windGustsKph;
  final double uvIndex;
  final double? humidity;
  final double? visibilityKm;
  final double? cloudCover;
  final double? precipitationMm;
  final int weatherCode; // WMO code from Open-Meteo
  final RiskTier riskTier;
  final CharacterMood mood;

  Map<String, dynamic> toJson() => {
    'time': time.toIso8601String(),
    'temperatureC': temperatureC,
    'feelsLikeC': feelsLikeC,
    'precipitationProbability': precipitationProbability,
    'windSpeedKph': windSpeedKph,
    'windGustsKph': windGustsKph,
    'uvIndex': uvIndex,
    'humidity': humidity,
    'visibilityKm': visibilityKm,
    'cloudCover': cloudCover,
    'precipitationMm': precipitationMm,
    'weatherCode': weatherCode,
    'riskTier': riskTier.name,
    'mood': mood.name,
  };

  factory HourlyForecast.fromJson(Map<String, dynamic> json) {
    return HourlyForecast(
      time: DateTime.parse(json['time'] as String),
      temperatureC: (json['temperatureC'] as num).toDouble(),
      feelsLikeC: (json['feelsLikeC'] as num).toDouble(),
      precipitationProbability: (json['precipitationProbability'] as num)
          .toInt(),
      windSpeedKph: (json['windSpeedKph'] as num).toDouble(),
      windGustsKph: (json['windGustsKph'] as num).toDouble(),
      uvIndex: (json['uvIndex'] as num).toDouble(),
      humidity: (json['humidity'] as num?)?.toDouble(),
      visibilityKm: (json['visibilityKm'] as num?)?.toDouble(),
      cloudCover: (json['cloudCover'] as num?)?.toDouble(),
      precipitationMm: (json['precipitationMm'] as num?)?.toDouble(),
      weatherCode: (json['weatherCode'] as num).toInt(),
      riskTier: RiskTier.fromName(json['riskTier'] as String?),
      mood: CharacterMood.fromName(json['mood'] as String?),
    );
  }
}

class WeatherSnapshot {
  const WeatherSnapshot({
    required this.locationLabel,
    required this.latitude,
    required this.longitude,
    required this.fetchedAt,
    required this.currentTempC,
    required this.currentFeelsLikeC,
    required this.currentPrecipProbability,
    required this.currentWindKph,
    required this.currentWindGustKph,
    required this.currentUvIndex,
    this.currentHumidity,
    this.currentVisibilityKm,
    this.currentCloudCover,
    this.currentPrecipitationMm,
    required this.currentWeatherCode,
    required this.riskTier,
    required this.mood,
    required this.hourly,
    this.alerts = const [],
    this.isFromCache = false,
  });

  final String locationLabel;
  final double latitude;
  final double longitude;
  final DateTime fetchedAt;
  final double currentTempC;
  final double currentFeelsLikeC;
  final int currentPrecipProbability; // 0..100
  final double currentWindKph;
  final double currentWindGustKph;
  final double currentUvIndex;
  final double? currentHumidity;
  final double? currentVisibilityKm;
  final double? currentCloudCover;
  final double? currentPrecipitationMm;
  final int currentWeatherCode;
  final RiskTier riskTier;
  final CharacterMood mood;
  final List<HourlyForecast> hourly;
  final List<WeatherAlert> alerts;
  final bool isFromCache;

  WeatherSnapshot copyWith({
    String? locationLabel,
    double? latitude,
    double? longitude,
    DateTime? fetchedAt,
    double? currentTempC,
    double? currentFeelsLikeC,
    int? currentPrecipProbability,
    double? currentWindKph,
    double? currentWindGustKph,
    double? currentUvIndex,
    double? currentHumidity,
    double? currentVisibilityKm,
    double? currentCloudCover,
    double? currentPrecipitationMm,
    int? currentWeatherCode,
    RiskTier? riskTier,
    CharacterMood? mood,
    List<HourlyForecast>? hourly,
    List<WeatherAlert>? alerts,
    bool? isFromCache,
  }) {
    return WeatherSnapshot(
      locationLabel: locationLabel ?? this.locationLabel,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      fetchedAt: fetchedAt ?? this.fetchedAt,
      currentTempC: currentTempC ?? this.currentTempC,
      currentFeelsLikeC: currentFeelsLikeC ?? this.currentFeelsLikeC,
      currentPrecipProbability:
          currentPrecipProbability ?? this.currentPrecipProbability,
      currentWindKph: currentWindKph ?? this.currentWindKph,
      currentWindGustKph: currentWindGustKph ?? this.currentWindGustKph,
      currentUvIndex: currentUvIndex ?? this.currentUvIndex,
      currentHumidity: currentHumidity ?? this.currentHumidity,
      currentVisibilityKm: currentVisibilityKm ?? this.currentVisibilityKm,
      currentCloudCover: currentCloudCover ?? this.currentCloudCover,
      currentPrecipitationMm:
          currentPrecipitationMm ?? this.currentPrecipitationMm,
      currentWeatherCode: currentWeatherCode ?? this.currentWeatherCode,
      riskTier: riskTier ?? this.riskTier,
      mood: mood ?? this.mood,
      hourly: hourly ?? this.hourly,
      alerts: alerts ?? this.alerts,
      isFromCache: isFromCache ?? this.isFromCache,
    );
  }

  Map<String, dynamic> toJson() => {
    'locationLabel': locationLabel,
    'latitude': latitude,
    'longitude': longitude,
    'fetchedAt': fetchedAt.toIso8601String(),
    'currentTempC': currentTempC,
    'currentFeelsLikeC': currentFeelsLikeC,
    'currentPrecipProbability': currentPrecipProbability,
    'currentWindKph': currentWindKph,
    'currentWindGustKph': currentWindGustKph,
    'currentUvIndex': currentUvIndex,
    'currentHumidity': currentHumidity,
    'currentVisibilityKm': currentVisibilityKm,
    'currentCloudCover': currentCloudCover,
    'currentPrecipitationMm': currentPrecipitationMm,
    'currentWeatherCode': currentWeatherCode,
    'riskTier': riskTier.name,
    'mood': mood.name,
    'hourly': hourly.map((h) => h.toJson()).toList(),
    'alerts': alerts.map((a) => a.toJson()).toList(),
    'isFromCache': isFromCache,
  };

  factory WeatherSnapshot.fromJson(Map<String, dynamic> json) {
    return WeatherSnapshot(
      locationLabel: json['locationLabel'] as String? ?? 'Unknown',
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      fetchedAt: DateTime.parse(json['fetchedAt'] as String),
      currentTempC: (json['currentTempC'] as num).toDouble(),
      currentFeelsLikeC: (json['currentFeelsLikeC'] as num).toDouble(),
      currentPrecipProbability: (json['currentPrecipProbability'] as num)
          .toInt(),
      currentWindKph: (json['currentWindKph'] as num).toDouble(),
      currentWindGustKph: (json['currentWindGustKph'] as num).toDouble(),
      currentUvIndex: (json['currentUvIndex'] as num).toDouble(),
      currentHumidity: (json['currentHumidity'] as num?)?.toDouble(),
      currentVisibilityKm: (json['currentVisibilityKm'] as num?)?.toDouble(),
      currentCloudCover: (json['currentCloudCover'] as num?)?.toDouble(),
      currentPrecipitationMm: (json['currentPrecipitationMm'] as num?)
          ?.toDouble(),
      currentWeatherCode: (json['currentWeatherCode'] as num).toInt(),
      riskTier: RiskTier.fromName(json['riskTier'] as String?),
      mood: CharacterMood.fromName(json['mood'] as String?),
      hourly: (json['hourly'] as List<dynamic>? ?? [])
          .map((e) => HourlyForecast.fromJson(e as Map<String, dynamic>))
          .toList(),
      alerts: (json['alerts'] as List<dynamic>? ?? [])
          .map((e) => WeatherAlert.fromJson(e as Map<String, dynamic>))
          .toList(),
      isFromCache: json['isFromCache'] as bool? ?? false,
    );
  }
}
