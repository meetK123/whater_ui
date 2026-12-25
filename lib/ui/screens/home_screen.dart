import 'package:flutter/foundation.dart';

import '../widgets/weather_lab.dart';
import '../widgets/weather_details.dart';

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
  WeatherPreset? _preset;
  WeatherSnapshot? _simulation;
  int _labHour = 0;

  Widget? get _labButton => !kDebugMode
      ? null
      : FloatingActionButton(
          tooltip: 'Weather Lab',
          onPressed: () async {
            final choice = await chooseWeather(context, _preset);
            if (!mounted || choice == null) return;
            setState(() {
              _preset = choice;
              _simulation = choice.forecast(DateTime.now());
              _labHour = 0;
            });
          },
          child: const Icon(Icons.science_outlined),
        );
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
    final snapshot = _simulation ?? _snapshot;
    final testing = _simulation != null;
    final index = testing ? _labHour : _selectedHourIndex;
    final persona = PersonaProfile.byId(_personaId);

    if (snapshot == null) {
      return Scaffold(
        floatingActionButton: _labButton,
        body: WeatherBackground(
          tier: RiskTier.chill,
          mood: CharacterMood.sunnyChill,
          hourOfDay: DateTime.now().hour,
          child: Center(
            child: _loading
                ? const CircularProgressIndicator(color: AppTheme.chillAccent)
                : TextButton.icon(
                    onPressed: () => _refreshWeather(forceLocation: true),
                    icon: const Icon(Icons.refresh),
                    label: const Text("Forecast unavailable · Retry"),
                  ),
          ),
        ),
      );
    }

    final HourlyForecast? activeHour = snapshot.hourly.isNotEmpty
        ? snapshot.hourly[index.clamp(0, snapshot.hourly.length - 1)]
        : null;

    final RiskTier tier = activeHour?.riskTier ?? snapshot.riskTier;
    final CharacterMood mood = activeHour?.mood ?? snapshot.mood;
    final int rainProb =
        activeHour?.precipitationProbability ??
        snapshot.currentPrecipProbability;
    final double tempC = activeHour?.temperatureC ?? snapshot.currentTempC;
    final double feelsLikeC =
        activeHour?.feelsLikeC ?? snapshot.currentFeelsLikeC;
    final double gustsKph =
        activeHour?.windGustsKph ?? snapshot.currentWindGustKph;
    final int hourOfDay = activeHour?.time.hour ?? DateTime.now().hour;

    final code = activeHour?.weatherCode ?? snapshot.currentWeatherCode;
    final snow = snowCode(code);
    final condition = conditionName(code, hourOfDay);
    final local = MaterialLocalizations.of(context);
    String stamp(DateTime time) =>
        '${local.formatShortDate(time.toLocal())} · ${local.formatTimeOfDay(TimeOfDay.fromDateTime(time.toLocal()))}';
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
      floatingActionButton: _labButton,
      appBar: testing
          ? AppBar(
              automaticallyImplyLeading: false,
              toolbarHeight: 68 + MediaQuery.textScalerOf(context).scale(22),
              title: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Testing Mode · ${_preset!.label}',
                    style: const TextStyle(fontSize: 15),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  TextButton.icon(
                    onPressed: () => setState(() {
                      _simulation = null;
                      _preset = null;
                    }),
                    icon: const Icon(Icons.undo),
                    label: const Text(
                      'Return to Live Weather',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            )
          : null,
      body: WeatherBackground(
        tier: tier,
        mood: mood,
        hourOfDay: hourOfDay,
        child: SafeArea(
          child: RefreshIndicator(
            onRefresh: testing
                ? () async {}
                : () => _refreshWeather(forceLocation: true),
            color: accent,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(
                20,
                12,
                20,
                kDebugMode ? 104 : 28,
              ),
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
                                Icon(
                                  Icons.location_on_rounded,
                                  size: 16,
                                  color: accent,
                                ),
                                const SizedBox(width: 4),
                                Expanded(
                                  child: Text(
                                    snapshot.locationLabel,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w700,
                                      color: AppTheme.textPrimary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${testing ? "Generated" : "Updated"} ${stamp(snapshot.fetchedAt)}',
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
                                  await widget.preferences.setSelectedPersona(
                                    id,
                                  );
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
                          backgroundColor: Color(persona.accentColorValue)
                              .withValues(alpha: 0.22),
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
                                  await widget.preferences.setAlertsEnabled(
                                    val,
                                  );
                                  if (val) {
                                    await widget.notifications
                                        .schedulePeriodicCheck(
                                          intervalHours: _intervalHours,
                                        );
                                  } else {
                                    await widget.notifications
                                        .cancelPeriodicCheck();
                                  }
                                },
                                onSevereOverrideChanged: (val) async {
                                  _severeOverride = val;
                                  await widget.preferences.setSevereOverride(
                                    val,
                                  );
                                },
                                onIntervalChanged: (hrs) async {
                                  _intervalHours = hrs;
                                  await widget.preferences
                                      .setAlertIntervalHours(hrs);
                                  if (_alertsEnabled) {
                                    await widget.notifications
                                        .schedulePeriodicCheck(
                                          intervalHours: hrs,
                                        );
                                  }
                                },
                                onTestNotification: () =>
                                    widget.notifications.showTestNotification(
                                      personaId: _personaId,
                                      snapshot: snapshot,
                                    ),
                                onSaveWeatherApiKey: (key) async {
                                  _weatherApiKey = key;
                                  await widget.preferences.setWeatherApiKey(
                                    key,
                                  );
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

                  Text(
                    '${tempC.round()}°C · $condition',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 29,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    'Feels like ${feelsLikeC.round()}°C  ·  ${tier.label}',
                    textAlign: TextAlign.center,
                  ),
                  if (activeHour != null)
                    Text(
                      'Forecast for ${stamp(activeHour.time)}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  Center(
                    child: PersonaCharacterView(
                      persona: persona,
                      mood: mood,
                      tier: tier,
                      size: 186,
                      gusts: gustsKph,
                      rainChance: rainProb,
                      weatherCode: code,
                      hourOfDay: hourOfDay,
                    ),
                  ),

                  const SizedBox(height: 10),

                  // Dialogue bubble (frosted glass card)
                  GlassCard(
                    borderColor: accent.withValues(alpha: 0.45),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          alignment: WrapAlignment.spaceBetween,
                          spacing: 8,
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
                          headline: snow
                              ? 'Snow Probability'
                              : 'Rain Probability',
                          subtitle: snow
                              ? 'Chance of snow'
                              : rainProb >= 75
                              ? 'Rain is likely'
                              : rainProb >= 40
                              ? 'Rain is possible'
                              : 'Rain is unlikely',
                        ),
                        Text(
                          snow
                              ? 'Snow is forecast for this hour.'
                              : code >= 95
                              ? 'Thunderstorms are forecast.'
                              : gustsKph >= 55
                              ? 'Strong gusts are forecast.'
                              : rainProb >= 40
                              ? 'Take an umbrella if you head out.'
                              : 'Low chance of rain this hour.',
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (snapshot.hourly.isNotEmpty)
                    GlassCard(
                      child: HourlyScrubber(
                        hourly: snapshot.hourly,
                        selectedIndex: index,
                        onChanged: (idx) {
                          setState(() {
                            if (testing) {
                              _labHour = idx;
                            } else {
                              _selectedHourIndex = idx;
                            }
                          });
                        },
                      ),
                    ),
                  const SizedBox(height: 20),
                  const Text(
                    'Weather details',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  WeatherDetails(
                    snapshot: snapshot,
                    hour: activeHour,
                    accent: accent,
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
