import 'package:flutter/material.dart';

import 'core/constants/app_constants.dart';
import 'core/interfaces/weather_contracts.dart';
import 'ui/screens/home_screen.dart';
import 'ui/state/preview_data.dart';
import 'ui/theme/app_theme.dart';

class SkepWeatherApp extends StatelessWidget {
  const SkepWeatherApp({
    super.key,
    this.repository,
    this.quoteBank,
    this.preferences,
    this.notifications,
  });

  final WeatherRepositoryContract? repository;
  final QuoteBankContract? quoteBank;
  final UserPreferencesContract? preferences;
  final NotificationSchedulerContract? notifications;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.buildDarkTheme(),
      home: HomeScreen(
        repository: repository ?? PreviewWeatherRepository(),
        quoteBank: quoteBank ?? PreviewQuoteBank(),
        preferences: preferences ?? PreviewPreferences(),
        notifications: notifications ?? PreviewNotificationScheduler(),
      ),
    );
  }
}
