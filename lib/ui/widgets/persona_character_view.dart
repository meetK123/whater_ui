import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../core/models/persona_models.dart';
import '../../core/models/weather_models.dart';
import '../theme/app_theme.dart';

/// Displays an animated character for the active persona & weather mood.
///
/// Supports dropping in Rive `.riv` State Machine files at `persona.riveAssetPath`
/// later. For now, renders a crisp, expressive CustomPainter character fallback
/// animated with `flutter_animate` so every mood feels alive at 60/120fps.
class PersonaCharacterView extends StatelessWidget {
  const PersonaCharacterView({
    super.key,
    required this.persona,
    required this.mood,
    required this.tier,
    this.size = 152,
  });

  final PersonaProfile persona;
  final CharacterMood mood;
  final RiskTier tier;
  final double size;

  @override
  Widget build(BuildContext context) {
    final accent = Color(persona.accentColorValue);
    final tierAccent = AppTheme.accentForTier(tier);

    Widget character = SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _ProceduralCharacterPainter(
          personaId: persona.id,
          mood: mood,
          personaAccent: accent,
          tierAccent: tierAccent,
        ),
      ),
    );

    // Expressive motion driven by current weather mood
    switch (mood) {
      case CharacterMood.shivering:
        character = character
            .animate(onPlay: (c) => c.repeat(reverse: true))
            .moveX(begin: -3, end: 3, duration: 110.ms, curve: Curves.easeInOut);
      case CharacterMood.stormAlert:
        character = character
            .animate(onPlay: (c) => c.repeat(reverse: true))
            .shake(hz: 3, offset: const Offset(2, 1), duration: 700.ms);
      case CharacterMood.windBlown:
        character = character
            .animate(onPlay: (c) => c.repeat(reverse: true))
            .rotate(begin: -0.05, end: 0.06, duration: 900.ms, curve: Curves.easeInOut);
      case CharacterMood.sweating:
      case CharacterMood.umbrellaReady:
      case CharacterMood.sunnyChill:
        character = character
            .animate(onPlay: (c) => c.repeat(reverse: true))
            .moveY(begin: -4, end: 4, duration: 1800.ms, curve: Curves.easeInOutSine);
    }

    return Semantics(
      label: '${persona.name} feeling ${mood.name}',
      child: character,
    );
  }
}

class _ProceduralCharacterPainter extends CustomPainter {
  _ProceduralCharacterPainter({
    required this.personaId,
    required this.mood,
    required this.personaAccent,
    required this.tierAccent,
  });

  final PersonaId personaId;
  final CharacterMood mood;
  final Color personaAccent;
  final Color tierAccent;

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height * 0.56);
    final r = size.width * 0.30;

    // Soft halo behind character
    final haloPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          tierAccent.withValues(alpha: 0.30),
          personaAccent.withValues(alpha: 0.08),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: c, radius: size.width * 0.48));
    canvas.drawCircle(c, size.width * 0.48, haloPaint);

    // Body / head silhouette
    final bodyPaint = Paint()..color = const Color(0xFF192234);
    final strokePaint = Paint()
      ..color = personaAccent.withValues(alpha: 0.85)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6;

    // Shoulders
    final shoulders = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(c.dx, c.dy + r * 1.1),
        width: r * 2.1,
        height: r * 0.95,
      ),
      Radius.circular(r * 0.48),
    );
    canvas.drawRRect(shoulders, bodyPaint);
    canvas.drawRRect(shoulders, strokePaint);

    // Head
    canvas.drawCircle(c, r, bodyPaint);
    canvas.drawCircle(c, r, strokePaint);

    // Persona-specific signature accessory
    if (personaId == PersonaId.dramaticNewsAnchor) {
      // Tie & microphone cue
      final tiePath = Path()
        ..moveTo(c.dx, c.dy + r * 0.85)
        ..lineTo(c.dx - r * 0.16, c.dy + r * 1.25)
        ..lineTo(c.dx, c.dy + r * 1.48)
        ..lineTo(c.dx + r * 0.16, c.dy + r * 1.25)
        ..close();
      canvas.drawPath(tiePath, Paint()..color = tierAccent);

      // Tiny mic stick
      canvas.drawLine(
        Offset(c.dx + r * 0.85, c.dy + r * 0.95),
        Offset(c.dx + r * 0.65, c.dy + r * 0.36),
        Paint()
          ..color = Colors.white70
          ..strokeWidth = 3,
      );
      canvas.drawCircle(
        Offset(c.dx + r * 0.62, c.dy + r * 0.30),
        r * 0.15,
        Paint()..color = personaAccent,
      );
    } else if (personaId == PersonaId.desiUncle) {
      // Iconic glasses & moustache
      final glassPaint = Paint()
        ..color = Colors.white.withValues(alpha: 0.9)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2;
      canvas.drawCircle(Offset(c.dx - r * 0.34, c.dy - r * 0.08), r * 0.22, glassPaint);
      canvas.drawCircle(Offset(c.dx + r * 0.34, c.dy - r * 0.08), r * 0.22, glassPaint);
      canvas.drawLine(
        Offset(c.dx - r * 0.12, c.dy - r * 0.08),
        Offset(c.dx + r * 0.12, c.dy - r * 0.08),
        glassPaint,
      );

      final stachePaint = Paint()
        ..color = Colors.white.withValues(alpha: 0.88)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4.2
        ..strokeCap = StrokeCap.round;
      canvas.drawArc(
        Rect.fromCenter(center: Offset(c.dx - r * 0.18, c.dy + r * 0.25), width: r * 0.42, height: r * 0.22),
        math.pi * 1.05,
        math.pi * 0.85,
        false,
        stachePaint,
      );
      canvas.drawArc(
        Rect.fromCenter(center: Offset(c.dx + r * 0.18, c.dy + r * 0.25), width: r * 0.42, height: r * 0.22),
        math.pi * 1.1,
        math.pi * 0.85,
        false,
        stachePaint,
      );
    } else {
      // Sarcastic Best Friend headphones
      final bandPaint = Paint()
        ..color = personaAccent
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4.0;
      canvas.drawArc(
        Rect.fromCircle(center: c, radius: r * 1.08),
        math.pi * 1.05,
        math.pi * 0.9,
        false,
        bandPaint,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset(c.dx - r * 1.04, c.dy), width: r * 0.28, height: r * 0.56),
          const Radius.circular(8),
        ),
        Paint()..color = personaAccent,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset(c.dx + r * 1.04, c.dy), width: r * 0.28, height: r * 0.56),
          const Radius.circular(8),
        ),
        Paint()..color = personaAccent,
      );
    }

    // Eyes
    final eyePaint = Paint()..color = Colors.white;
    final leftEye = Offset(c.dx - r * 0.34, c.dy - r * 0.08);
    final rightEye = Offset(c.dx + r * 0.34, c.dy - r * 0.08);
    canvas.drawCircle(leftEye, mood == CharacterMood.stormAlert ? 4.2 : 3.4, eyePaint);
    canvas.drawCircle(rightEye, mood == CharacterMood.stormAlert ? 4.2 : 3.4, eyePaint);

    // Sarcastic eyebrow tilt
    final browPaint = Paint()
      ..color = Colors.white70
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round;
    if (mood == CharacterMood.stormAlert) {
      canvas.drawLine(
        Offset(leftEye.dx - 8, leftEye.dy - 14),
        Offset(leftEye.dx + 8, leftEye.dy - 9),
        browPaint,
      );
      canvas.drawLine(
        Offset(rightEye.dx - 8, rightEye.dy - 9),
        Offset(rightEye.dx + 8, rightEye.dy - 14),
        browPaint,
      );
    } else {
      canvas.drawLine(
        Offset(leftEye.dx - 8, leftEye.dy - 12),
        Offset(leftEye.dx + 8, leftEye.dy - 11),
        browPaint,
      );
      canvas.drawLine(
        Offset(rightEye.dx - 8, rightEye.dy - 14),
        Offset(rightEye.dx + 8, rightEye.dy - 10),
        browPaint,
      );
    }

    // Mouth based on mood
    final mouthPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.9)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;
    if (mood == CharacterMood.sunnyChill) {
      canvas.drawArc(
        Rect.fromCenter(center: Offset(c.dx, c.dy + r * 0.32), width: r * 0.56, height: r * 0.28),
        0.2,
        math.pi - 0.4,
        false,
        mouthPaint,
      );
    } else if (mood == CharacterMood.stormAlert || mood == CharacterMood.shivering) {
      canvas.drawOval(
        Rect.fromCenter(center: Offset(c.dx, c.dy + r * 0.42), width: r * 0.32, height: r * 0.24),
        mouthPaint,
      );
    } else {
      // Classic dry smirk
      canvas.drawLine(
        Offset(c.dx - r * 0.26, c.dy + r * 0.42),
        Offset(c.dx + r * 0.28, c.dy + r * 0.35),
        mouthPaint,
      );
    }

    // Weather prop overlay
    if (mood == CharacterMood.umbrellaReady || mood == CharacterMood.stormAlert) {
      final umbrellaCenter = Offset(c.dx, c.dy - r * 1.18);
      final canopyPaint = Paint()..color = tierAccent.withValues(alpha: 0.92);
      canvas.drawArc(
        Rect.fromCenter(center: umbrellaCenter, width: r * 2.5, height: r * 1.15),
        math.pi,
        math.pi,
        true,
        canopyPaint,
      );
      canvas.drawLine(
        umbrellaCenter,
        Offset(c.dx, c.dy - r * 0.92),
        Paint()
          ..color = Colors.white70
          ..strokeWidth = 2.5,
      );
    } else if (mood == CharacterMood.sweating) {
      final dropPath = Path()
        ..moveTo(c.dx + r * 0.65, c.dy - r * 0.62)
        ..quadraticBezierTo(c.dx + r * 0.85, c.dy - r * 0.28, c.dx + r * 0.65, c.dy - r * 0.18)
        ..quadraticBezierTo(c.dx + r * 0.45, c.dy - r * 0.28, c.dx + r * 0.65, c.dy - r * 0.62);
      canvas.drawPath(dropPath, Paint()..color = const Color(0xFF7CE7FF));
    }
  }

  @override
  bool shouldRepaint(covariant _ProceduralCharacterPainter oldDelegate) {
    return oldDelegate.personaId != personaId ||
        oldDelegate.mood != mood ||
        oldDelegate.personaAccent != personaAccent ||
        oldDelegate.tierAccent != tierAccent;
  }
}
