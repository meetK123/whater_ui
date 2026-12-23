import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'background/notification_service.dart';
import 'data/persona_quote_bank.dart';
import 'data/repositories/weather_repository.dart';
import 'data/services/weather_cache_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final cache = WeatherCacheService();
  final notifications = NotificationService();
  await notifications.initialize();
  if (await cache.getAlertsEnabled()) {
    await notifications.schedulePeriodicCheck(
      intervalHours: await cache.getAlertIntervalHours(),
    );
  }
  runApp(
    ProviderScope(
      child: SkepWeatherApp(
        repository: WeatherRepository(cache: cache),
        quoteBank: PersonaQuoteBank(),
        preferences: cache,
        notifications: notifications,
      ),
    ),
  );
}
