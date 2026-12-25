import 'package:flutter/material.dart';

import '../../core/models/weather_models.dart';
import '../theme/app_theme.dart';

/// Interactive hourly timeline scrubber that lets users slide through forecasts
/// and watch probability, temperature, mood, and character quotes morph live.
class HourlyScrubber extends StatelessWidget {
  const HourlyScrubber({
    super.key,
    required this.hourly,
    required this.selectedIndex,
    required this.onChanged,
  });

  final List<HourlyForecast> hourly;
  final int selectedIndex;
  final ValueChanged<int> onChanged;

  String _formatHour(DateTime dt, int index) {
    if (index == 0 && DateTime.now().difference(dt).inMinutes.abs() < 60) {
      return 'NOW';
    }
    final h = dt.hour;
    final suffix = h >= 12 ? 'PM' : 'AM';
    final display = h % 12 == 0 ? 12 : h % 12;
    return '$display $suffix';
  }

  @override
  Widget build(BuildContext context) {
    if (hourly.isEmpty) return const SizedBox.shrink();

    final safeIndex = selectedIndex.clamp(0, hourly.length - 1);
    final active = hourly[safeIndex];
    final accent = AppTheme.accentForTier(active.riskTier);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          spacing: 10,
          children: [
            const Text(
              'TIMELINE SCRUBBER',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.2,
                color: AppTheme.textSecondary,
              ),
            ),
            Text(
              _formatHour(active.time, safeIndex),
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: accent,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        // Compact probability spark-bars (no BackdropFilter inside list!)
        SizedBox(
          height: 52,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: List.generate(hourly.length, (index) {
              final item = hourly[index];
              final isSelected = index == safeIndex;
              final barAccent = AppTheme.accentForTier(item.riskTier);
              final heightFactor = (item.precipitationProbability / 100.0)
                  .clamp(0.14, 1.0);

              return Expanded(
                child: GestureDetector(
                  onTap: () => onChanged(index),
                  behavior: HitTestBehavior.opaque,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 2),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      curve: Curves.easeOut,
                      height: 46 * heightFactor,
                      decoration: BoxDecoration(
                        color: isSelected
                            ? barAccent
                            : barAccent.withValues(alpha: 0.25),
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
        const SizedBox(height: 4),
        if (hourly.length > 1)
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: accent,
              inactiveTrackColor: Colors.white.withValues(alpha: 0.14),
              thumbColor: Colors.white,
              overlayColor: accent.withValues(alpha: 0.22),
              trackHeight: 4,
            ),
            child: Slider(
              value: safeIndex.toDouble(),
              min: 0,
              max: (hourly.length - 1).toDouble(),
              divisions: hourly.length - 1,
              onChanged: (v) => onChanged(v.round()),
            ),
          ),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          spacing: 10,
          children: [
            Text(
              _formatHour(hourly.first.time, 0),
              style: const TextStyle(
                fontSize: 11,
                color: AppTheme.textSecondary,
              ),
            ),
            Text(
              '${active.temperatureC.round()}°C • ${active.precipitationProbability}% precip.',
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: AppTheme.textPrimary,
              ),
            ),
            Text(
              _formatHour(hourly[hourly.length - 1].time, hourly.length - 1),
              style: const TextStyle(
                fontSize: 11,
                color: AppTheme.textSecondary,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
