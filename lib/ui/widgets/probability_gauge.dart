import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Smoothly animated arc gauge for precipitation probability, wind gusts, and UV.
class ProbabilityGauge extends StatelessWidget {
  const ProbabilityGauge({
    super.key,
    required this.probability,
    required this.accentColor,
    required this.headline,
    required this.subtitle,
    this.size = 196,
  });

  /// 0..100 integer probability.
  final int probability;
  final Color accentColor;
  final String headline;
  final String subtitle;
  final double size;

  @override
  Widget build(BuildContext context) {
    final clamped = probability.clamp(0, 100);

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: clamped / 100.0),
      duration: const Duration(milliseconds: 520),
      curve: Curves.easeOutCubic,
      builder: (context, value, _) {
        return SizedBox(
          width: size,
          height: size * 0.72,
          child: Stack(
            alignment: Alignment.center,
            children: [
              CustomPaint(
                size: Size(size, size * 0.72),
                painter: _ArcGaugePainter(
                  progress: value,
                  accentColor: accentColor,
                ),
              ),
              Positioned(
                top: size * 0.20,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${(value * 100).round()}%',
                      style: const TextStyle(
                        fontSize: 44,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -1.8,
                        color: AppTheme.textPrimary,
                        height: 1.0,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      headline.toUpperCase(),
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.2,
                        color: accentColor,
                      ),
                    ),
                    const SizedBox(height: 4),
                    SizedBox(
                      width: size * 0.78,
                      child: Text(
                        subtitle,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: AppTheme.textSecondary,
                          height: 1.2,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ArcGaugePainter extends CustomPainter {
  _ArcGaugePainter({
    required this.progress,
    required this.accentColor,
  });

  final double progress;
  final Color accentColor;

  @override
  void paint(Canvas canvas, Size size) {
    const startAngle = math.pi * 0.82;
    const sweepAngle = math.pi * 1.36;
    final center = Offset(size.width / 2, size.height * 0.70);
    final radius = math.min(size.width, size.height * 1.35) * 0.44;
    final rect = Rect.fromCircle(center: center, radius: radius);

    final trackPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.12)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 14
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(rect, startAngle, sweepAngle, false, trackPaint);

    final activePaint = Paint()
      ..shader = SweepGradient(
        startAngle: startAngle,
        endAngle: startAngle + sweepAngle,
        colors: [
          accentColor.withValues(alpha: 0.65),
          accentColor,
        ],
      ).createShader(rect)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 14
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      rect,
      startAngle,
      sweepAngle * progress.clamp(0.02, 1.0),
      false,
      activePaint,
    );

    // Indicator dot on the arc tip
    final dotAngle = startAngle + sweepAngle * progress;
    final dotOffset = Offset(
      center.dx + math.cos(dotAngle) * radius,
      center.dy + math.sin(dotAngle) * radius,
    );
    canvas.drawCircle(dotOffset, 7, Paint()..color = Colors.white);
    canvas.drawCircle(dotOffset, 4, Paint()..color = accentColor);
  }

  @override
  bool shouldRepaint(covariant _ArcGaugePainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.accentColor != accentColor;
  }
}

class MiniStatPill extends StatelessWidget {
  const MiniStatPill({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    this.accent = AppTheme.textPrimary,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 16, color: accent),
            const SizedBox(height: 6),
            Text(
              value,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: const TextStyle(
                fontSize: 11,
                color: AppTheme.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
