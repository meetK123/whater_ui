import 'package:flutter/material.dart';

import '../../core/models/weather_models.dart';
import '../theme/app_theme.dart';
import '../widgets/glass_card.dart';
import '../widgets/weather_background.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({
    super.key,
    required this.alertsEnabled,
    required this.severeOverride,
    required this.intervalHours,
    required this.onAlertsChanged,
    required this.onSevereOverrideChanged,
    required this.onIntervalChanged,
    required this.onTestNotification,
    required this.onSaveWeatherApiKey,
    this.initialWeatherApiKey,
  });

  final bool alertsEnabled;
  final bool severeOverride;
  final int intervalHours;
  final String? initialWeatherApiKey;
  final ValueChanged<bool> onAlertsChanged;
  final ValueChanged<bool> onSevereOverrideChanged;
  final ValueChanged<int> onIntervalChanged;
  final Future<void> Function() onTestNotification;
  final ValueChanged<String?> onSaveWeatherApiKey;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late bool _alertsEnabled = widget.alertsEnabled;
  late bool _severeOverride = widget.severeOverride;
  late int _intervalHours = widget.intervalHours;
  late final TextEditingController _apiKeyController =
      TextEditingController(text: widget.initialWeatherApiKey ?? '');

  @override
  void dispose() {
    _apiKeyController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(title: const Text('Settings & Alerts')),
      body: WeatherBackground(
        tier: RiskTier.chill,
        mood: CharacterMood.sunnyChill,
        hourOfDay: DateTime.now().hour,
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
            children: [
              GlassCard(
                enableBlur: false,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'BACKGROUND ALERTS',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.2,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Persona weather check-ins'),
                      subtitle: const Text(
                        'Runs silently every few hours via Android WorkManager',
                      ),
                      value: _alertsEnabled,
                      onChanged: (val) {
                        setState(() => _alertsEnabled = val);
                        widget.onAlertsChanged(val);
                      },
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Tone down sarcasm in storms'),
                      subtitle: const Text(
                        'Keep Tier 3 warnings clear and actionable',
                      ),
                      value: _severeOverride,
                      onChanged: (val) {
                        setState(() => _severeOverride = val);
                        widget.onSevereOverrideChanged(val);
                      },
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Check frequency',
                      style: TextStyle(
                        color: AppTheme.textPrimary,
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: SegmentedButton<int>(
                        segments: const [
                          ButtonSegment(value: 3, label: Text('3h')),
                          ButtonSegment(value: 4, label: Text('4h')),
                          ButtonSegment(value: 6, label: Text('6h')),
                        ],
                        selected: {_intervalHours},
                        onSelectionChanged: (sel) {
                          final next = sel.first;
                          setState(() => _intervalHours = next);
                          widget.onIntervalChanged(next);
                        },
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () async {
                          await widget.onTestNotification();
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Test alert queued!'),
                              ),
                            );
                          }
                        },
                        icon: const Icon(Icons.notifications_active_outlined),
                        label: const Text('Send Test Alert'),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              GlassCard(
                enableBlur: false,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'OPTIONAL SEVERE ALERTS SOURCE',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.2,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Open-Meteo works free with no key. Add a WeatherAPI.com key to enable official government storm alerts.',
                      style: TextStyle(
                        fontSize: 12.5,
                        color: AppTheme.textSecondary,
                        height: 1.35,
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _apiKeyController,
                      obscureText: true,
                      decoration: InputDecoration(
                        hintText: 'WeatherAPI.com key (optional)',
                        filled: true,
                        fillColor: Colors.white.withValues(alpha: 0.06),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: const BorderSide(color: AppTheme.glassBorder),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: () {
                          final trimmed = _apiKeyController.text.trim();
                          widget.onSaveWeatherApiKey(
                              trimmed.isEmpty ? null : trimmed);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('API key preference saved.'),
                            ),
                          );
                        },
                        child: const Text('Save Key'),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
