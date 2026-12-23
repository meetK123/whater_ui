import 'package:workmanager/workmanager.dart';

import '../core/constants/app_constants.dart';
import '../core/interfaces/weather_contracts.dart';
import '../core/models/persona_models.dart';
import '../core/models/weather_models.dart';
import 'weather_worker.dart';

class NotificationService implements NotificationSchedulerContract {
  Future<void>? _initialization;
  @override
  Future<void> initialize() => _initialization ??= _init();

  Future<void> _init() async {
    await initializeNotifications();
    await Workmanager().initialize(callbackDispatcher);
  }

  @override
  Future<bool> requestPermission() async {
    await initialize();
    return requestAndroidPermission();
  }

  @override
  Future<void> schedulePeriodicCheck({
    int intervalHours = AppConstants.defaultAlertIntervalHours,
  }) async {
    if (intervalHours < 1) {
      throw ArgumentError.value(intervalHours, 'intervalHours');
    }
    await initialize();
    await Workmanager().registerPeriodicTask(
      AppConstants.weatherWorkerUniqueName,
      AppConstants.weatherWorkerTaskName,
      frequency: Duration(hours: intervalHours),
      existingWorkPolicy: ExistingPeriodicWorkPolicy.update,
      constraints: Constraints(networkType: NetworkType.connected),
    );
  }

  @override
  Future<void> cancelPeriodicCheck() async {
    await initialize();
    await Workmanager().cancelByUniqueName(
      AppConstants.weatherWorkerUniqueName,
    );
  }

  @override
  Future<void> showTestNotification({
    required PersonaId personaId,
    required WeatherSnapshot snapshot,
  }) async {
    await initialize();
    await showWeatherNotification(personaId, snapshot, test: true);
  }
}
