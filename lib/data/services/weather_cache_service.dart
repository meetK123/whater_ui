import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../core/constants/app_constants.dart';
import '../../core/interfaces/weather_contracts.dart';
import '../../core/models/persona_models.dart';
import '../../core/models/weather_models.dart';

class WeatherCacheService implements UserPreferencesContract {
  // Read through to platform storage so the worker sees foreground changes.
  final _prefs = SharedPreferencesAsync();

  Future<T?> _read<T>(
    String key,
    T Function(Map<String, dynamic>) decode,
  ) async {
    try {
      final raw = await _prefs.getString(key);
      if (raw == null) return null;
      return decode(jsonDecode(raw) as Map<String, dynamic>);
    } on FormatException {
      return null;
    } on TypeError {
      return null;
    }
  }

  Future<WeatherSnapshot?> loadSnapshot() async {
    final snapshot = await _read(
      AppConstants.keyCachedSnapshot,
      WeatherSnapshot.fromJson,
    );
    if (snapshot == null || snapshot.hourly.isEmpty) return null;
    return snapshot.copyWith(isFromCache: true);
  }

  Future<void> saveSnapshot(WeatherSnapshot value) =>
      _prefs.setString(AppConstants.keyCachedSnapshot, jsonEncode(value));
  Future<Coordinates?> loadCoordinates() =>
      _read(AppConstants.keyCachedCoordinates, Coordinates.fromJson);
  Future<void> saveCoordinates(Coordinates value) =>
      _prefs.setString(AppConstants.keyCachedCoordinates, jsonEncode(value));

  @override
  Future<PersonaId> getSelectedPersona() async => PersonaId.fromName(
    await _prefs.getString(AppConstants.keySelectedPersona),
  );
  @override
  Future<void> setSelectedPersona(PersonaId personaId) =>
      _prefs.setString(AppConstants.keySelectedPersona, personaId.name);
  @override
  Future<bool> getAlertsEnabled() async =>
      await _prefs.getBool(AppConstants.keyAlertsEnabled) ?? true;
  @override
  Future<void> setAlertsEnabled(bool enabled) =>
      _prefs.setBool(AppConstants.keyAlertsEnabled, enabled);
  @override
  Future<bool> getSevereOverride() async =>
      await _prefs.getBool(AppConstants.keySevereOverride) ?? true;
  @override
  Future<void> setSevereOverride(bool enabled) =>
      _prefs.setBool(AppConstants.keySevereOverride, enabled);
  @override
  Future<int> getAlertIntervalHours() async =>
      await _prefs.getInt(AppConstants.keyAlertIntervalHours) ??
      AppConstants.defaultAlertIntervalHours;
  @override
  Future<void> setAlertIntervalHours(int hours) {
    if (hours < 1) throw ArgumentError.value(hours, 'hours');
    return _prefs.setInt(AppConstants.keyAlertIntervalHours, hours);
  }

  @override
  Future<String?> getWeatherApiKey() =>
      _prefs.getString(AppConstants.keyWeatherApiKey);
  @override
  Future<void> setWeatherApiKey(String? key) {
    final value = key?.trim();
    if (value == null || value.isEmpty) {
      return _prefs.remove(AppConstants.keyWeatherApiKey);
    }
    return _prefs.setString(AppConstants.keyWeatherApiKey, value);
  }
}
