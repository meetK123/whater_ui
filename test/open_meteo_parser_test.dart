import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:skep_weather/core/constants/app_constants.dart';
import 'package:skep_weather/core/models/weather_models.dart';
import 'package:skep_weather/data/services/open_meteo_service.dart';
import 'package:skep_weather/data/services/weather_api_alert_service.dart';

void main() {
  const location = Coordinates(latitude: 19, longitude: 72, label: 'Mumbai');
  Map<String, dynamic> fixture() => {
    'time': [1704067200, 1704070800],
    'temperature_2m': [27, 28.5],
    'apparent_temperature': [29.3, 31],
    'precipitation_probability': [40, 70],
    'weather_code': [61, 95],
    'wind_speed_10m': [12, 13],
    'wind_gusts_10m': [21.5, 30],
    'uv_index': [0, 1.2],
    'relative_humidity_2m': [71, 82],
    'visibility': [8200, null],
    'cloud_cover': [68, 90],
    'precipitation': [.8, 2.5],
  };

  test(
    'hourly request maps first hour and classifies later hours independently',
    () async {
      final client = MockClient((request) async {
        expect(
          request.url.toString(),
          startsWith(AppConstants.openMeteoBaseUrl),
        );
        final query = request.url.queryParameters;
        expect(
          query['hourly']!.split(','),
          unorderedEquals(fixture().keys.skip(1)),
        );
        expect(query['forecast_hours'], '24');
        expect(query['timeformat'], 'unixtime');
        return http.Response(jsonEncode({'hourly': fixture()}), 200);
      });
      final snapshot = await OpenMeteoService(client: client).fetch(location);
      expect(snapshot.locationLabel, 'Mumbai');
      expect(snapshot.currentVisibilityKm, 8.2);
      expect(snapshot.hourly.last.visibilityKm, isNull);
      expect(snapshot.currentHumidity, 71);
      expect(snapshot.currentCloudCover, 68);
      expect(
        WeatherSnapshot.fromJson(snapshot.toJson()).hourly.last.precipitationMm,
        2.5,
      );
      expect(snapshot.currentTempC, 27);
      expect(snapshot.currentFeelsLikeC, 29.3);
      expect(snapshot.currentWindKph, 12);
      expect(snapshot.currentWindGustKph, 21.5);
      expect(snapshot.currentUvIndex, 0);
      expect(snapshot.currentWeatherCode, 61);
      expect(snapshot.currentPrecipProbability, 40);
      expect(snapshot.mood, CharacterMood.umbrellaReady);
      expect(snapshot.riskTier, RiskTier.uncertain);
      expect(snapshot.hourly.first.time.toUtc(), DateTime.utc(2024));
      expect(snapshot.hourly.last.riskTier, RiskTier.severe);
      expect(snapshot.hourly.last.uvIndex, 1.2);
    },
  );

  test('rejects missing, empty, misaligned and null data', () {
    for (final hourly in [
      null,
      {},
      {...fixture(), 'time': []},
      {
        ...fixture(),
        'weather_code': [95],
      },
      {
        ...fixture(),
        'wind_gusts_10m': [null, 2],
      },
    ]) {
      expect(
        () => OpenMeteoService.parse({'hourly': hourly}, location),
        throwsFormatException,
      );
    }
  });
  test(
    'optional alerts skip blank keys and exclude expired or minor alerts',
    () async {
      var requests = 0;
      final service = WeatherApiAlertService(
        client: MockClient((request) async {
          requests++;
          return http.Response(
            jsonEncode({
              'alerts': {
                'alert': [
                  {'severity': 'Severe', 'headline': 'Strong winds'},
                  {'severity': 'Extreme', 'expires': '2000-01-01'},
                  {'severity': 'Minor'},
                ],
              },
            }),
            200,
          );
        }),
      );
      expect(await service.fetch(location, ' '), isEmpty);
      expect(requests, 0);
      expect(
        (await service.fetch(location, 'example')).single.title,
        'Strong winds',
      );
    },
  );
}
