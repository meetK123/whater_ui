import 'package:flutter/material.dart';

import '../../core/interfaces/weather_contracts.dart';
import '../../core/models/persona_models.dart';
import '../../core/models/weather_models.dart';
import '../theme/app_theme.dart';
import '../widgets/glass_card.dart';
import '../widgets/hourly_scrubber.dart';
import '../widgets/persona_character_view.dart';
import '../widgets/probability_gauge.dart';
import '../widgets/weather_background.dart';
import 'persona_picker_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.repository,
    required this.quoteBank,
    required this.preferences,
    required this.notifications,
  });

  final WeatherRepositoryContract repository;
  final QuoteBankContract quoteBank;
  final UserPreferencesContract preferences;
  final NotificationSchedulerContract notifications;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  WeatherSnapshot? _snapshot;
  PersonaId _personaId = PersonaId.sarcasticBestFriend;
  int _selectedHourIndex = 0;
  bool _loading = true;
  bool _alertsEnabled = true;
  bool _severeOverride = true;
  int _intervalHours = 3;
  String? _weatherApiKey;
  String _lastQuoteSignature = '';
  int _quoteTransitionId = 0;

  @override
  void initState() {
    super.initState();
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    await widget.quoteBank.ensureLoaded();
    final persona = await widget.preferences.getSelectedPersona();
    final alerts = await widget.preferences.getAlertsEnabled();
    final severe = await widget.preferences.getSevereOverride();
    final interval = await widget.preferences.getAlertIntervalHours();
    final key = await widget.preferences.getWeatherApiKey();
    final cached = await widget.repository.loadCachedWeather();

    if (mounted) {
      setState(() {
        _personaId = persona;
        _alertsEnabled = alerts;
        _severeOverride = severe;
        _intervalHours = interval;
        _weatherApiKey = key;
        if (cached != null) {
          _snapshot = cached;
          _loading = false;
        }
      });
    }

    await _refreshWeather();
  }

  Future<void> _refreshWeather({bool forceLocation = false}) async {
    try {
      final latest = await widget.repository.fetchLatestWeather(
        forceLocationRefresh: forceLocation,
      );
      if (mounted) {
        setState(() {
          _snapshot = latest;
          _loading = false;
          if (_selectedHourIndex >= latest.hourly.length) {
            _selectedHourIndex = 0;
          }
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final snapshot = _snapshot;
    final persona = PersonaProfile.byId(_personaId);

    if (_loading || snapshot == null) {
      return Scaffold(
        body: WeatherBackground(
          tier: RiskTier.chill,
          mood: CharacterMood.sunnyChill,
          hourOfDay: DateTime.now().hour,
          child: const Center(
            child: CircularProgressIndicator(color: AppTheme.chillAccent),
          ),
        ),
      );
    }

    final HourlyForecast? activeHour = snapshot.hourly.isNotEmpty
        ? snapshot.hourly[_selectedHourIndex.clamp(0, snapshot.hourly.length - 1)]
        : null;

    final RiskTier tier = activeHour?.riskTier ?? snapshot.riskTier;
    final CharacterMood mood = activeHour?.mood ?? snapshot.mood;
    final int rainProb =
        activeHour?.precipitationProbability ?? snapshot.currentPrecipProbability;
    final double tempC = activeHour?.temperatureC ?? snapshot.currentTempC;
    final double feelsLikeC =
        activeHour?.feelsLikeC ?? snapshot.currentFeelsLikeC;
    final double gustsKph =
        activeHour?.windGustsKph ?? snapshot.currentWindGustKph;
    final double uvIndex = activeHour?.uvIndex ?? snapshot.currentUvIndex;
    final int hourOfDay = activeHour?.time.hour ?? DateTime.now().hour;

    final accent = AppTheme.accentForTier(tier);
    final line = widget.quoteBank.pickLine(
      personaId: _personaId,
      riskTier: tier,
      mood: mood,
      precipitationProbability: rainProb,
      temperatureC: tempC,
    );
    final quoteSignature = '${_personaId.name}|${tier.name}|${line.text}';
    if (quoteSignature != _lastQuoteSignature) {
      _lastQuoteSignature = quoteSignature;
      _quoteTransitionId++;
    }

    return Scaffold(
      body: WeatherBackground(
        tier: tier,
        mood: mood,
        hourOfDay: hourOfDay,
        child: SafeArea(
          child: RefreshIndicator(
            onRefresh: () => _refreshWeather(forceLocation: true),
            color: accent,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Top header
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(Icons.location_on_rounded,
                                    size: 16, color: accent),
                                const SizedBox(width: 4),
                                Text(
                                  snapshot.locationLabel,
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w700,
                                    color: AppTheme.textPrimary,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${tier.label} • ${tempC.round()}°C (feels ${feelsLikeC.round()}°)',
                              style: const TextStyle(
                                fontSize: 12.5,
                                color: AppTheme.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'Switch persona',
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => PersonaPickerScreen(
                                selectedPersona: _personaId,
                                onSelect: (id) async {
                                  await widget.preferences
                                      .setSelectedPersona(id);
                                  if (mounted) {
                                    setState(() => _personaId = id);
                                  }
                                },
                              ),
                            ),
                          );
                        },
                        icon: CircleAvatar(
                          radius: 17,
                          backgroundColor:
                              Color(persona.accentColorValue).withValues(alpha: 0.22),
                          child: Text(
                            persona.shortName.substring(0, 1),
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              color: Color(persona.accentColorValue),
                            ),
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Settings',
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => SettingsScreen(
                                alertsEnabled: _alertsEnabled,
                                severeOverride: _severeOverride,
                                intervalHours: _intervalHours,
                                initialWeatherApiKey: _weatherApiKey,
                                onAlertsChanged: (val) async {
                                  _alertsEnabled = val;
                                  await widget.preferences
                                      .setAlertsEnabled(val);
                                  if (val) {
                                    await widget.notifications
                                        .schedulePeriodicCheck(
                                            intervalHours: _intervalHours);
                                  } else {
                                    await widget.notifications
                                        .cancelPeriodicCheck();
                                  }
                                },
                                onSevereOverrideChanged: (val) async {
                                  _severeOverride = val;
                                  await widget.preferences
                                      .setSevereOverride(val);
                                },
                                onIntervalChanged: (hrs) async {
                                  _intervalHours = hrs;
                                  await widget.preferences
                                      .setAlertIntervalHours(hrs);
                                  if (_alertsEnabled) {
                                    await widget.notifications
                                        .schedulePeriodicCheck(
                                            intervalHours: hrs);
                                  }
                                },
                                onTestNotification: () => widget.notifications
                                    .showTestNotification(
                                  personaId: _personaId,
                                  snapshot: snapshot,
                                ),
                                onSaveWeatherApiKey: (key) async {
                                  _weatherApiKey = key;
                                  await widget.preferences
                                      .setWeatherApiKey(key);
                                },
                              ),
                            ),
                          );
                        },
                        icon: const Icon(Icons.tune_rounded),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  // Animated character & temperature hero
                  Center(
                    child: PersonaCharacterView(
                      persona: persona,
                      mood: mood,
                      tier: tier,
                      size: 186,
                    ),
                  ),

                  const SizedBox(height: 10),

                  // Dialogue bubble (frosted glass card)
                  GlassCard(
                    borderColor: accent.withValues(alpha: 0.45),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              line.headline,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1.2,
                                color: accent,
                              ),
                            ),
                            Text(
                              persona.shortName.toUpperCase(),
                              style: const TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 1.0,
                                color: AppTheme.textSecondary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 240),
                          child: Text(
                            '"${line.text}"',
                            key: ValueKey(_quoteTransitionId),
                            style: const TextStyle(
                              fontSize: 15.5,
                              fontWeight: FontWeight.w500,
                              height: 1.4,
                              color: AppTheme.textPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Probability-first hero gauge
                  GlassCard(
                    child: Column(
                      children: [
                        ProbabilityGauge(
                          probability: rainProb,
                          accentColor: accent,
                          headline: 'Rain Probability',
                          subtitle: tier == RiskTier.severe
                              ? 'Storm-level confidence. Stay indoors.'
                              : tier == RiskTier.uncertain
                                  ? 'Forecast says maybe. Carry an umbrella.'
                                  : 'Low odds of getting soaked.',
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            MiniStatPill(
                              icon: Icons.thermostat_rounded,
                              label: 'Temp',
                              value: '${tempC.round()}°C',
                              accent: accent,
                            ),
                            const SizedBox(width: 10),
                            MiniStatPill(
                              icon: Icons.air_rounded,
                              label: 'Gusts',
                              value: '${gustsKph.round()} kph',
                              accent: AppTheme.textPrimary,
                            ),
                            const SizedBox(width: 10),
                            MiniStatPill(
                              icon: Icons.wb_sunny_outlined,
                              label: 'UV Index',
                              value: uvIndex.toStringAsFixed(1),
                              accent: AppTheme.uncertainAccent,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Hourly timeline scrubber
                  GlassCard(
                    child: HourlyScrubber(
                      hourly: snapshot.hourly,
                      selectedIndex: _selectedHourIndex,
                      onChanged: (idx) {
                        setState(() => _selectedHourIndex = idx);
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
