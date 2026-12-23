import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:workmanager/workmanager.dart';

import '../core/constants/app_constants.dart';
import '../core/models/persona_models.dart';
import '../core/models/weather_models.dart';
import '../data/persona_quote_bank.dart';
import '../data/repositories/weather_repository.dart';
import '../data/services/weather_cache_service.dart';

final _plugin = FlutterLocalNotificationsPlugin();
final _quotes = PersonaQuoteBank();

Future<void> initializeNotifications() async {
  await _plugin.initialize(
    settings: const InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
    ),
  );
}

Future<bool> requestAndroidPermission() async {
  final android = _plugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();
  return await android?.requestNotificationsPermission() ?? false;
}

Future<void> showWeatherNotification(
  PersonaId persona,
  WeatherSnapshot snapshot, {
  bool test = false,
}) async {
  await _quotes.ensureLoaded();
  final line = _quotes.pickLine(
    personaId: persona,
    riskTier: snapshot.riskTier,
    mood: snapshot.mood,
    precipitationProbability: snapshot.currentPrecipProbability,
    temperatureC: snapshot.currentTempC,
  );
  final severe = snapshot.riskTier == RiskTier.severe;
  final direct = severe && await WeatherCacheService().getSevereOverride();
  final title = direct ? 'Weather warning' : line.headline;
  final message = direct
      ? 'Check local warnings and postpone outdoor plans.'
      : line.text;
  final body = [
    if (snapshot.alerts.isNotEmpty) snapshot.alerts.first.title,
    '${snapshot.currentTempC.round()}°C • ${snapshot.currentPrecipProbability}% rain • Gusts ${snapshot.currentWindGustKph.round()} km/h',
    message,
  ].join('\n');
  await _plugin.show(
    id: test ? 2 : 1,
    title: '$title • ${snapshot.locationLabel}',
    body: body,
    notificationDetails: NotificationDetails(
      android: AndroidNotificationDetails(
        AppConstants.notificationChannelId,
        AppConstants.notificationChannelName,
        channelDescription: AppConstants.notificationChannelDescription,
        importance: Importance.high,
        priority: severe ? Priority.high : Priority.defaultPriority,
        styleInformation: BigTextStyleInformation(body),
      ),
    ),
  );
}

@pragma('vm:entry-point')
void callbackDispatcher() {
  WidgetsFlutterBinding.ensureInitialized();
  Workmanager().executeTask((task, inputData) async {
    if (task != AppConstants.weatherWorkerTaskName) return true;
    try {
      final cache = WeatherCacheService();
      if (!await cache.getAlertsEnabled()) return true;
      final snapshot = await WeatherRepository(
        cache: cache,
        background: true,
      ).fetchLatestWeather();
      if (!await cache.getAlertsEnabled()) return true;
      await initializeNotifications();
      await showWeatherNotification(await cache.getSelectedPersona(), snapshot);
      return true;
    } catch (_) {
      // Request a retry without exposing request URLs or personal data.
      return false;
    }
  });
}
