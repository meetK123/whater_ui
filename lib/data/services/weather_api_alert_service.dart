import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../core/constants/app_constants.dart';
import '../../core/models/weather_models.dart';

class WeatherApiAlertService {
  WeatherApiAlertService({this.client});
  final http.Client? client;

  Future<List<WeatherAlert>> fetch(Coordinates location, String? apiKey) async {
    final key = apiKey?.trim();
    if (key == null || key.isEmpty) return const [];
    final uri = Uri.parse(AppConstants.weatherApiBaseUrl).replace(
      queryParameters: {
        'key': key,
        'q': '${location.latitude},${location.longitude}',
        'days': '1',
        'alerts': 'yes',
        'aqi': 'no',
      },
    );
    try {
      final response = await (client?.get(uri) ?? http.get(uri)).timeout(
        const Duration(seconds: 5),
      );
      if (response.statusCode != 200) return const [];
      final data = jsonDecode(utf8.decode(response.bodyBytes));
      if (data is! Map || data['alerts'] is! Map) return const [];
      final rows = data['alerts']['alert'];
      if (rows is! List) return const [];
      final alerts = <WeatherAlert>[];
      final now = DateTime.now();
      for (final row in rows.whereType<Map>()) {
        String field(String key) => row[key]?.toString().trim() ?? '';
        final severity = field('severity').toLowerCase();
        if (severity != 'severe' && severity != 'extreme') continue;
        final expiry = DateTime.tryParse(field('expires'));
        if (expiry != null && !expiry.isAfter(now)) continue;
        final title = field('headline').isEmpty
            ? field('event')
            : field('headline');
        alerts.add(
          WeatherAlert(
            id: '$title|${field('effective')}|${field('areas')}',
            title: title.isEmpty ? 'Severe weather alert' : title,
            description: [
              field('desc'),
              field('instruction'),
            ].where((s) => s.isNotEmpty).join('\n'),
            severity: severity,
            expiresAt: expiry,
          ),
        );
      }
      return alerts;
    } on Exception {
      // A failed optional feed must not hide the forecast or log the key.
      return const [];
    }
  }
}
