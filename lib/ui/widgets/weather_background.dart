import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/models/weather_models.dart';
import '../theme/app_theme.dart';

/// Dynamic atmospheric background with smooth time-of-day gradients and
/// lightweight CustomPainter particles (rain, drifting clouds, sun flares, wind streaks).
class WeatherBackground extends StatefulWidget {
  const WeatherBackground({
    super.key,
    required this.tier,
    required this.mood,
    required this.hourOfDay,
    required this.child,
  });

  final RiskTier tier;
  final CharacterMood mood;
  final int hourOfDay;
  final Widget child;

  @override
  State<WeatherBackground> createState() => _WeatherBackgroundState();
}

class _WeatherBackgroundState extends State<WeatherBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.gradientFor(
      tier: widget.tier,
      mood: widget.mood,
      hourOfDay: widget.hourOfDay,
    );
    final accent = AppTheme.accentForTier(widget.tier);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 650),
      curve: Curves.easeOutCubic,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: colors,
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          IgnorePointer(
            child: RepaintBoundary(
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, _) {
                  return CustomPaint(
                    painter: _WeatherParticlesPainter(
                      progress: _controller.value,
                      tier: widget.tier,
                      mood: widget.mood,
                      accentColor: accent,
                    ),
                  );
                },
              ),
            ),
          ),
          widget.child,
        ],
      ),
    );
  }
}

class _WeatherParticlesPainter extends CustomPainter {
  _WeatherParticlesPainter({
    required this.progress,
    required this.tier,
    required this.mood,
    required this.accentColor,
  });

  final double progress;
  final RiskTier tier;
  final CharacterMood mood;
  final Color accentColor;

  @override
  void paint(Canvas canvas, Size size) {
    // Ambient glow orb at top-right
    final glowCenter = Offset(
      size.width * 0.78 + math.sin(progress * math.pi * 2) * 18,
      size.height * 0.16 + math.cos(progress * math.pi * 2) * 12,
    );
    final glowPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          accentColor.withValues(alpha: tier == RiskTier.severe ? 0.24 : 0.16),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: glowCenter, radius: size.width * 0.55));
    canvas.drawCircle(glowCenter, size.width * 0.55, glowPaint);

    // Drifting soft cloud bands
    final cloudPaint = Paint()
      ..color = Colors.white.withValues(alpha: mood == CharacterMood.sunnyChill ? 0.035 : 0.055);
    for (int i = 0; i < 4; i++) {
      final base = (progress + i * 0.27) % 1.0;
      final cx = base * (size.width + 260) - 130;
      final cy = size.height * (0.14 + i * 0.16);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset(cx, cy), width: 170 + i * 28, height: 34),
          const Radius.circular(24),
        ),
        cloudPaint,
      );
    }

    // Rain / storm droplets
    if (mood == CharacterMood.umbrellaReady ||
        mood == CharacterMood.stormAlert ||
        tier == RiskTier.severe) {
      final count = tier == RiskTier.severe ? 48 : 28;
      final rainPaint = Paint()
        ..color = Colors.white.withValues(alpha: tier == RiskTier.severe ? 0.26 : 0.18)
        ..strokeWidth = tier == RiskTier.severe ? 1.8 : 1.2
        ..strokeCap = StrokeCap.round;
      for (int i = 0; i < count; i++) {
        final seedX = ((i * 73) % 100) / 100.0;
        final seedY = ((i * 41) % 100) / 100.0;
        final speed = tier == RiskTier.severe ? 3.0 : 2.0;
        final y = ((seedY + progress * speed) % 1.0) * (size.height + 40) - 20;
        final x = (seedX * size.width) - (tier == RiskTier.severe ? 18 : 6);
        final len = tier == RiskTier.severe ? 22.0 : 14.0;
        canvas.drawLine(Offset(x, y), Offset(x - 5, y + len), rainPaint);
      }
    }

    // Wind streaks
    if (mood == CharacterMood.windBlown || tier == RiskTier.severe) {
      final windPaint = Paint()
        ..color = Colors.white.withValues(alpha: 0.12)
        ..strokeWidth = 1.4
        ..strokeCap = StrokeCap.round;
      for (int i = 0; i < 8; i++) {
        final p = (progress * 1.8 + i * 0.19) % 1.0;
        final x = p * (size.width + 180) - 90;
        final y = size.height * (0.2 + (i % 5) * 0.14);
        canvas.drawLine(Offset(x, y), Offset(x + 76, y), windPaint);
      }
    }

    // Subtle heat shimmer / sun flare specks
    if (mood == CharacterMood.sweating || mood == CharacterMood.sunnyChill) {
      final speckPaint = Paint()..color = accentColor.withValues(alpha: 0.14);
      for (int i = 0; i < 12; i++) {
        final phase = progress * math.pi * 2 + i * 0.8;
        final x = size.width * (((i * 29) % 100) / 100.0);
        final y = size.height * (((i * 53) % 70) / 100.0) + math.sin(phase) * 8;
        canvas.drawCircle(Offset(x, y), 2.5 + (i % 3), speckPaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _WeatherParticlesPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.tier != tier ||
        oldDelegate.mood != mood ||
        oldDelegate.accentColor != accentColor;
  }
}
