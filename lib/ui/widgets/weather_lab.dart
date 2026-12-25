import 'dart:math';

import 'package:flutter/material.dart';

import '../../core/models/weather_models.dart';
import '../../domain/risk_engine.dart';

enum WeatherPreset {
  sunny('Sunny', Icons.wb_sunny, 0, 27, 28, 0, 45, 24, 2, 0, 10, 16, 6),
  partly(
    'Partly cloudy',
    Icons.cloud_queue,
    2,
    25,
    26,
    15,
    57,
    18,
    48,
    0,
    11,
    19,
    4,
  ),
  cloudy('Overcast', Icons.cloud, 3, 23, 23, 30, 69, 14, 98, 0, 15, 23, 2),
  heat(
    'Heatwave',
    Icons.local_fire_department,
    0,
    45,
    49,
    0,
    22,
    15,
    1,
    0,
    12,
    24,
    11,
  ),
  light('Light rain', Icons.umbrella, 61, 24, 25, 55, 78, 8, 77, .8, 12, 23, 2),
  heavy(
    'Heavy rain',
    Icons.water_drop,
    65,
    21,
    19,
    95,
    94,
    2,
    100,
    12,
    24,
    42,
    1,
  ),
  thunder(
    'Thunderstorm',
    Icons.thunderstorm,
    95,
    20,
    17,
    100,
    96,
    1,
    100,
    18,
    38,
    69,
    0,
  ),
  wind('Strong wind', Icons.air, 2, 22, 18, 10, 49, 21, 39, 0, 33, 49, 4),
  tornado(
    'Tornado simulation',
    Icons.tornado,
    95,
    19,
    14,
    70,
    89,
    2,
    99,
    6,
    85,
    145,
    0,
  ),
  snow('Snowfall', Icons.ac_unit, 73, -5, -10, 80, 91, 2, 98, 2, 16, 30, 1),
  freeze(
    'Freezing',
    Icons.severe_cold,
    0,
    -15,
    -22,
    5,
    49,
    22,
    4,
    0,
    18,
    31,
    2,
  ),
  fog('Dense fog', Icons.foggy, 48, 16, 15, 10, 99, .15, 100, 0, 4, 7, 1),
  night(
    'Clear night',
    Icons.nightlight_round,
    0,
    18,
    18,
    0,
    55,
    25,
    0,
    0,
    6,
    10,
    0,
  );

  const WeatherPreset(
    this.label,
    this.icon,
    this.code,
    this.temp,
    this.feels,
    this.chance,
    this.humidity,
    this.visibility,
    this.cover,
    this.mm,
    this.speed,
    this.gust,
    this.uv,
  );
  final String label;
  final IconData icon;
  final int code, chance;
  final double temp, feels, humidity, visibility, cover, mm, speed, gust, uv;

  WeatherSnapshot forecast(DateTime now) {
    final start = DateTime(
      now.year,
      now.month,
      now.day,
      this == night ? 22 : 12,
    );
    final hours = List.generate(24, (i) {
      final time = start.add(Duration(hours: i));
      final light = max(0.0, cos((time.hour - 12) * pi / 12));
      final delta = (cos(i * pi / 12) - 1) * (this == night ? -3 : 2);
      final prob = (chance + sin(i * pi / 6) * min(8, chance)).round().clamp(
        0,
        100,
      );
      final peak = gust + sin(i * pi / 4) * 3;
      final risk = RiskEngine.classify(
        precipitationProbability: prob,
        windGustsKph: peak,
        temperatureC: temp + delta,
        weatherCode: code,
      );
      return HourlyForecast(
        time: time,
        temperatureC: temp + delta,
        feelsLikeC: feels + delta,
        precipitationProbability: prob,
        windSpeedKph: speed,
        windGustsKph: peak,
        uvIndex: uv * light,
        weatherCode: code,
        humidity: humidity,
        visibilityKm: visibility,
        cloudCover: cover,
        precipitationMm: mm * prob / max(1, chance),
        riskTier: risk.tier,
        mood: this == snow ? CharacterMood.shivering : risk.mood,
      );
    });
    final h = hours.first;
    return WeatherSnapshot(
      locationLabel: 'Weather Lab',
      latitude: 0,
      longitude: 0,
      fetchedAt: now,
      currentTempC: temp,
      currentFeelsLikeC: feels,
      currentPrecipProbability: chance,
      currentWindKph: speed,
      currentWindGustKph: gust,
      currentUvIndex: h.uvIndex,
      currentWeatherCode: code,
      currentHumidity: humidity,
      currentVisibilityKm: visibility,
      currentCloudCover: cover,
      currentPrecipitationMm: mm,
      riskTier: h.riskTier,
      mood: h.mood,
      hourly: hours,
    );
  }
}

Future<WeatherPreset?> chooseWeather(
  BuildContext context,
  WeatherPreset? selected,
) => showModalBottomSheet<WeatherPreset>(
  context: context,
  showDragHandle: true,
  useSafeArea: true,
  isScrollControlled: true,
  backgroundColor: const Color(0xf51a293e),
  builder: (context) => FractionallySizedBox(
    heightFactor: .78,
    child: SafeArea(
      child: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          const Text(
            'Weather Lab',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const Text('Simulate a 24-hour forecast on this device.'),
          const SizedBox(height: 12),
          for (final preset in WeatherPreset.values)
            ListTile(
              selected: preset == selected,
              leading: Icon(preset.icon),
              title: Text(preset.label),
              subtitle: Text(
                '${preset.temp.round()}°C   ·   ${preset.chance}% precipitation',
              ),
              trailing: Icon(
                preset == selected ? Icons.check_circle : Icons.chevron_right,
              ),
              onTap: () => Navigator.pop(context, preset),
            ),
        ],
      ),
    ),
  ),
);
