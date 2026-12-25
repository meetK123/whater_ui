import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../core/constants/app_constants.dart';
import '../../core/models/weather_models.dart';
import '../../domain/risk_engine.dart';

class OpenMeteoService {
  OpenMeteoService({this.client});
  final http.Client? client;
  static const _fields = [
    'temperature_2m',
    'apparent_temperature',
    'precipitation_probability',
    'weather_code',
    'wind_speed_10m',
    'wind_gusts_10m',
    'uv_index',
  ];

  static const _extras = [
    'relative_humidity_2m',
    'visibility',
    'cloud_cover',
    'precipitation',
  ];

  Future<WeatherSnapshot> fetch(Coordinates location) async {
    final uri = Uri.parse(AppConstants.openMeteoBaseUrl).replace(
      queryParameters: {
        'latitude': location.latitude.toString(),
        'longitude': location.longitude.toString(),
        'hourly': [..._fields, ..._extras].join(','),
        'forecast_hours': '24',
        'timeformat': 'unixtime',
        'wind_speed_unit': 'kmh',
        'temperature_unit': 'celsius',
      },
    );
    final response = await (client?.get(uri) ?? http.get(uri)).timeout(
      const Duration(seconds: 10),
    );
    if (response.statusCode != 200) {
      throw http.ClientException('Open-Meteo returned ${response.statusCode}');
    }
    final data = jsonDecode(response.body);
    if (data is! Map<String, dynamic>) {
      throw const FormatException('Invalid forecast');
    }
    return parse(data, location);
  }

  // forecast_hours starts with the current hour. Epoch seconds avoid ambiguous
  // wall-clock times when the location and the phone use different time zones.
  static WeatherSnapshot parse(
    Map<String, dynamic> data,
    Coordinates location,
  ) {
    final hourly = data['hourly'];
    if (hourly is! Map) throw const FormatException('Missing hourly data');
    final times = hourly['time'];
    if (times is! List || times.isEmpty) {
      throw const FormatException('Missing hourly times');
    }
    final columns = <String, List<dynamic>>{};
    for (final key in _fields) {
      final values = hourly[key];
      if (values is! List || values.length != times.length) {
        throw FormatException('Invalid column $key');
      }
      columns[key] = values;
    }
    final hours = List<HourlyForecast>.generate(times.length, (i) {
      num read(String key) {
        final value = columns[key]![i];
        if (value is! num || !value.isFinite) {
          throw FormatException('Invalid $key at hour $i');
        }
        return value;
      }

      double? extra(String key) {
        final values = hourly[key];
        if (values is! List || values.length != times.length) return null;
        final v = values[i];
        return v is num && v.isFinite && v >= 0 ? v.toDouble() : null;
      }

      final visibility = extra('visibility');
      final raw = times[i];
      final time = switch (raw) {
        int seconds => DateTime.fromMillisecondsSinceEpoch(seconds * 1000),
        String iso => DateTime.parse(iso).toLocal(),
        _ => throw const FormatException('Invalid time'),
      };
      final temp = read('temperature_2m').toDouble();
      final rain = read('precipitation_probability').round().clamp(0, 100);
      final gusts = read('wind_gusts_10m').toDouble();
      final code = read('weather_code').toInt();
      final risk = RiskEngine.classify(
        precipitationProbability: rain,
        windGustsKph: gusts,
        temperatureC: temp,
        weatherCode: code,
      );
      return HourlyForecast(
        time: time,
        temperatureC: temp,
        feelsLikeC: read('apparent_temperature').toDouble(),
        precipitationProbability: rain,
        windSpeedKph: read('wind_speed_10m').toDouble(),
        windGustsKph: gusts,
        uvIndex: read('uv_index').toDouble(),
        weatherCode: code,
        humidity: extra('relative_humidity_2m'),
        visibilityKm: visibility == null ? null : visibility / 1000,
        cloudCover: extra('cloud_cover'),
        precipitationMm: extra('precipitation'),
        riskTier: risk.tier,
        mood: risk.mood,
      );
    }, growable: false);
    final now = hours.first;
    return WeatherSnapshot(
      locationLabel: location.label ?? 'Current location',
      latitude: location.latitude,
      longitude: location.longitude,
      fetchedAt: DateTime.now(),
      currentTempC: now.temperatureC,
      currentFeelsLikeC: now.feelsLikeC,
      currentPrecipProbability: now.precipitationProbability,
      currentWindKph: now.windSpeedKph,
      currentWindGustKph: now.windGustsKph,
      currentUvIndex: now.uvIndex,
      currentHumidity: now.humidity,
      currentCloudCover: now.cloudCover,
      currentVisibilityKm: now.visibilityKm,
      currentPrecipitationMm: now.precipitationMm,
      currentWeatherCode: now.weatherCode,
      riskTier: now.riskTier,
      mood: now.mood,
      hourly: hours,
    );
  }
}
