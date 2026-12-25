import 'package:flutter/material.dart';

import '../../core/models/weather_models.dart';
import '../theme/app_theme.dart';
import 'glass_card.dart';

bool snowCode(int code) => code >= 71 && code <= 77 || code == 85 || code == 86;
String conditionName(int code, int hour) => switch (code) {
  0 => hour < 6 || hour >= 19 ? 'Clear night' : 'Sunny',
  1 => 'Mostly clear',
  2 => 'Partly cloudy',
  3 => 'Overcast',
  45 || 48 => 'Fog',
  51 || 53 || 55 => 'Drizzle',
  56 || 57 => 'Freezing drizzle',
  61 => 'Light rain',
  63 => 'Rain',
  65 => 'Heavy rain',
  66 || 67 => 'Freezing rain',
  71 || 73 || 75 || 77 => 'Snowfall',
  80 || 81 || 82 => 'Rain showers',
  85 || 86 => 'Snow showers',
  95 => 'Thunderstorm',
  96 || 99 => 'Thunderstorm with hail',
  _ => 'Conditions unavailable',
};

class WeatherDetails extends StatelessWidget {
  const WeatherDetails({
    super.key,
    required this.snapshot,
    required this.hour,
    required this.accent,
  });
  final WeatherSnapshot snapshot;
  final HourlyForecast? hour;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final h = hour;
    final temp = h?.temperatureC ?? snapshot.currentTempC;
    final feels = h?.feelsLikeC ?? snapshot.currentFeelsLikeC;
    final wind = h?.windSpeedKph ?? snapshot.currentWindKph;
    final gust = h?.windGustsKph ?? snapshot.currentWindGustKph;
    final uv = h?.uvIndex ?? snapshot.currentUvIndex;
    final rh = h == null ? snapshot.currentHumidity : h.humidity;
    final km = h == null ? snapshot.currentVisibilityKm : h.visibilityKm;
    final clouds = h == null ? snapshot.currentCloudCover : h.cloudCover;
    final amount = h == null
        ? snapshot.currentPrecipitationMm
        : h.precipitationMm;
    final items = <(IconData, String, String?, String, String)>[
      (
        Icons.thermostat,
        'Feels like',
        '${feels.round()}°C',
        feels.round() == temp.round()
            ? 'Matches air temperature'
            : feels > temp
            ? 'Feels warmer'
            : 'Feels cooler',
        'How warm or cold the air feels when wind, moisture and sunlight are considered.',
      ),
      (
        Icons.water_drop_outlined,
        'Humidity',
        rh == null ? null : '${rh.round()}%',
        (rh ?? 0) > 70
            ? 'Humid air'
            : (rh ?? 0) < 35
            ? 'Dry air'
            : 'Moderate humidity',
        'Relative humidity compares water vapour in the air with how much it can hold at this temperature.',
      ),
      (
        Icons.air,
        'Wind speed',
        '${wind.round()} km/h',
        wind < 6
            ? 'Light air'
            : wind < 20
            ? 'Breezy'
            : wind < 35
            ? 'Moderate wind'
            : 'Strong wind',
        'Forecast wind speed near the ground. Gusts can briefly exceed this value.',
      ),
      (
        Icons.speed,
        'Wind gusts',
        '${gust.round()} km/h',
        gust >= 55
            ? 'Powerful gusts'
            : gust >= 35
            ? 'Strong bursts'
            : 'Lighter gusts',
        'The fastest brief bursts of wind expected during this hour.',
      ),
      (
        Icons.wb_sunny_outlined,
        'UV index',
        uv.toStringAsFixed(1),
        uv < 3
            ? 'Low'
            : uv < 6
            ? 'Moderate'
            : uv < 8
            ? 'High'
            : uv < 11
            ? 'Very high'
            : 'Extreme',
        'Higher values mean stronger ultraviolet radiation from the sun.',
      ),
      (
        Icons.visibility_outlined,
        'Visibility',
        km == null
            ? null
            : km < 1
            ? '${(km * 1000).round()} m'
            : '${km.toStringAsFixed(1)} km',
        (km ?? 0) < 1
            ? 'Very limited'
            : (km ?? 0) < 5
            ? 'Reduced visibility'
            : 'Good visibility',
        'How far you can see horizontally. Fog, rain and snow can shorten this distance.',
      ),
      (
        Icons.cloud_outlined,
        'Cloud cover',
        clouds == null ? null : '${clouds.round()}%',
        (clouds ?? 0) >= 90
            ? 'Overcast'
            : (clouds ?? 0) >= 60
            ? 'Mostly cloudy'
            : (clouds ?? 0) > 20
            ? 'Partly cloudy'
            : 'Mostly clear',
        'The percentage of sky covered by clouds. Cloud cover alone does not predict rain.',
      ),
      (
        Icons.grain,
        'Precipitation',
        amount == null ? null : '${amount.toStringAsFixed(1)} mm',
        amount == 0 ? 'Dry hour' : 'Hourly total',
        'Expected water from rain, showers and melted snow over the hour. The probability gauge shows how likely precipitation is.',
      ),
    ];
    return LayoutBuilder(
      builder: (context, b) {
        final narrow =
            b.maxWidth < 310 || MediaQuery.textScalerOf(context).scale(14) > 18;
        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            for (final (icon, label, value, summary, explanation) in items)
              SizedBox(
                width: narrow ? b.maxWidth : (b.maxWidth - 12) / 2,
                child: Semantics(
                  button: true,
                  child: GestureDetector(
                    onTap: () => showModalBottomSheet<void>(
                      context: context,
                      showDragHandle: true,
                      builder: (_) => SafeArea(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '$label  ·  ${value ?? "Unavailable"}',
                                style: Theme.of(context).textTheme.titleLarge,
                              ),
                              const SizedBox(height: 12),
                              Text(explanation),
                              if (value == null)
                                const Text(
                                  'This forecast has no reading for the selected hour.',
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    child: GlassCard(
                      enableBlur: false,
                      padding: const EdgeInsets.all(14),
                      borderRadius: 20,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(icon, color: accent, size: 19),
                              const Spacer(),
                              const Icon(
                                Icons.info_outline,
                                size: 15,
                                color: AppTheme.textSecondary,
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            label,
                            style: const TextStyle(
                              color: AppTheme.textSecondary,
                              fontSize: 13,
                            ),
                          ),
                          Text(
                            value ?? '—',
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            value == null ? 'Unavailable' : summary,
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppTheme.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
