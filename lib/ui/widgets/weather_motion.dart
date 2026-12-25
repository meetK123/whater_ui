part of 'persona_character_view.dart';

// Coordinates are in the original 512 px portraits. The arm masks follow
// the shoulder seams so the metal joints stay anchored during rotation.
class _Mask extends CustomClipper<Path> {
  _Mask(this.path);
  final Path path;
  @override
  Path getClip(Size size) => path;
  @override
  bool shouldReclip(_Mask old) => path != old.path;
}

Widget _frame(_SceneState state, Widget image) {
  final w = state.widget;
  final t = state.clock.value * 24;
  final p = state.tap.value;
  final hit = sin(p * pi);
  final phase = t * pi;
  final cold = w.mood == CharacterMood.shivering;
  final hot = w.mood == CharacterMood.sweating;
  final storm = w.mood == CharacterMood.stormAlert;
  final umbrella = w.mood == CharacterMood.umbrellaReady;
  final windy = w.wind >= .6;
  final gust = w.wind >= 1 ? pow(sin(t * pi / 6), 4).toDouble() : 0.0;
  final shake = cold
      ? sin(phase * 16) * 5
      : storm
      ? sin(phase * 8) * 3
      : 0.0;
  final pose = state.pose;
  final spin = windy ? 2 * pi * Curves.easeInOut.transform(p) : 0.0;
  final angle =
      (pose?.angle ?? (windy ? -.12 : 0)) +
      sin(phase) * (.025 + w.wind * .08) +
      gust * .26 * sin(phase * 3) +
      spin;
  final dx = pose?.x ?? shake + 12 * w.wind * sin(phase);
  final dy = (pose?.y ?? sin(phase * 2 / 3) * 10) - hit * 28 - gust * 32;
  final blink = pow(max(0.0, cos(phase / 2 + 1.7)), 320).toDouble();
  final eyeScale = 1 - .9 * max(blink, hit * (windy ? 0 : .8));
  final parts = <Widget>[];
  var body = Path()..addRect(const Rect.fromLTWH(0, 0, 512, 512));
  void layer(Path mask, Offset pivot, double rotation, {double scale = 1}) {
    body = Path.combine(PathOperation.difference, body, mask);
    parts.add(
      Transform(
        alignment: Alignment.topLeft,
        transform: Matrix4.identity()
          ..translateByDouble(pivot.dx, pivot.dy, 0, 1)
          ..rotateZ(rotation)
          ..scaleByDouble(1, scale, 1, 1)
          ..translateByDouble(-pivot.dx, -pivot.dy, 0, 1),
        child: ClipPath(clipper: _Mask(mask), child: image),
      ),
    );
  }

  for (final x in [213.0, 300.0]) {
    final eye = Rect.fromCenter(
      center: Offset(x, cold || storm ? 254 : 262),
      width: 62,
      height: cold || storm ? 54 : 39,
    );
    parts.add(
      Positioned.fromRect(
        rect: eye,
        child: const DecoratedBox(
          decoration: BoxDecoration(
            color: Color(0xff101319),
            shape: BoxShape.circle,
          ),
        ),
      ),
    );
    layer(Path()..addOval(eye), eye.center, 0, scale: eyeScale);
  }
  final wave = hit * sin(p * pi * 5);
  if (cold) {
    for (final x in [176.0, 342.0]) {
      layer(
        Path()..addOval(
          Rect.fromCenter(center: Offset(x, 354), width: 80, height: 46),
        ),
        Offset(x, 354),
        .06 * sin(phase * 14) + wave * .18,
      );
    }
  } else {
    layer(
      Path()
        ..moveTo(25, 265)
        ..lineTo(112, 265)
        ..lineTo(153, 329)
        ..lineTo(110, 425)
        ..lineTo(25, 425)
        ..close(),
      const Offset(145, 324),
      (pose?.left ?? 0) +
          (hot ? 0.23 : .085) * sin(phase * (hot ? 3 : 1)) +
          .45 * wave +
          gust * .48,
    );
    if (umbrella) {
      layer(
        Path()
          ..moveTo(202, 0)
          ..lineTo(512, 0)
          ..lineTo(512, 250)
          ..lineTo(395, 250)
          ..quadraticBezierTo(350, 114, 217, 131)
          ..close(),
        const Offset(390, 233),
        .024 * sin(phase) + wave * .085,
      );
    } else {
      layer(
        Path()
          ..moveTo(484, 265)
          ..lineTo(421, 265)
          ..lineTo(398, 303)
          ..lineTo(380, 317)
          ..lineTo(368, 333)
          ..lineTo(406, 425)
          ..lineTo(484, 425)
          ..close(),
        const Offset(372, 324),
        (pose?.right ?? 0) - .10 * sin(phase + .6) - gust * .52 - hit * .28,
      );
    }
  }
  Widget fx(bool front) =>
      CustomPaint(painter: _Weather(w, t, gust, hit, front));
  return Stack(
    fit: StackFit.expand,
    children: [
      fx(false),
      Transform.translate(
        offset: Offset(dx, dy),
        child: Transform.rotate(
          angle: angle,
          child: Stack(
            fit: StackFit.expand,
            children: [
              ClipPath(clipper: _Mask(body), child: image),
              ...parts,
            ],
          ),
        ),
      ),
      fx(true),
    ],
  );
}

class _Weather extends CustomPainter {
  _Weather(this.w, this.t, this.gust, this.hit, this.front);
  final _Scene w;
  final double t, gust, hit;
  final bool front;
  @override
  bool shouldRepaint(_Weather old) => true;
  @override
  void paint(Canvas c, Size size) {
    const ice = Color(0xffa3edff);
    final pen = Paint()..strokeCap = StrokeCap.round;
    void line(Offset a, Offset b, Color color, double width) {
      pen
        ..style = PaintingStyle.stroke
        ..strokeWidth = width
        ..color = color;
      c.drawLine(a, b, pen);
    }

    void dot(Offset o, double r, Color color) {
      c.drawCircle(
        o,
        r,
        pen
          ..style = PaintingStyle.fill
          ..color = color,
      );
    }

    void mist(Offset o, double r, Color color) {
      final rect = Rect.fromCircle(center: o, radius: r);
      c.drawOval(
        rect,
        Paint()
          ..shader = RadialGradient(colors: [color, color.withValues(alpha: 0)])
              .createShader(rect),
      );
    }

    if (!front) {
      c.drawOval(
        Rect.fromCenter(
          center: const Offset(256, 437),
          width: 180 + 20 * sin(t * pi),
          height: 20,
        ),
        Paint()..color = Colors.black26,
      );
      if (w.cloudy || w.fog || w.mood == CharacterMood.stormAlert) {
        for (int i = 0; i < 6; i++) {
          mist(
            Offset(
              (i * 113 + t * 32) % 768 - 128,
              90 + 25 * sin(i + t * pi / 3),
            ),
            124,
            const Color(0x558faec6),
          );
        }
      }
      if (w.night && !w.fog && w.rain == 0) {
        mist(const Offset(122, 108), 86, const Color(0x669edbff));
        dot(const Offset(122, 108), 28, const Color(0xffd8edff));
        for (int i = 0; i < 9; i++) {
          dot(
            Offset(50 + i * 49.0, 42 + 36 * sin(i * 7)),
            2 + sin(t * pi + i),
            Colors.white70,
          );
        }
      }
      if (!w.night &&
          !w.cloudy &&
          w.mood == CharacterMood.sunnyChill &&
          !w.fog &&
          w.rain == 0) {
        const sun = Offset(128, 126);
        mist(sun, 106, const Color(0x99ffda78));
        for (int i = 0; i < 12; i++) {
          final a = i * pi / 6 + t * pi / 12;
          line(
            sun + Offset.fromDirection(a, 32),
            sun + Offset.fromDirection(a, 54 + 10 * sin(t * pi + i)),
            const Color(0x88ffe6a2),
            4,
          );
        }
      }
    }
    if (w.fog && front) {
      for (int i = 0; i < 5; i++) {
        mist(
          Offset(
            (t * 32 + i * 157) % 768 - 128,
            360 + 26 * cos(i + t * pi / 4),
          ),
          134,
          const Color(0x55e0efff),
        );
      }
    }
    if (w.wind >= .6) {
      for (int i = 0; i < 32; i++) {
        final h = i / 32;
        final a = t * pi * 3 + i * 2.4;
        final radius = 36 + 205 * h;
        final center = Offset(220 + 52 * sin(t * pi + h * 4), 448 - 386 * h);
        if ((sin(a) > 0) == front) {
          final color = ice.withValues(alpha: gust * (front ? 0.34 : .65));
          final rect = Rect.fromCenter(
            center: center,
            width: radius * 2,
            height: radius * .34,
          );
          c.drawArc(
            rect,
            a - .55,
            1.1,
            false,
            pen
              ..style = PaintingStyle.stroke
              ..strokeWidth = 3 + 5 * h
              ..color = color,
          );
          if (i % 4 == 0) {
            dot(
              center + Offset(radius * cos(a), radius * .17 * sin(a)),
              5,
              Colors.amber.withValues(alpha: gust * .6),
            );
          }
        }
      }
      if (!front) {
        for (int i = 0; i < 10; i++) {
          final x = (t * 384 + i * 97) % 768 - 128;
          final y = 65.0 + i * 38;
          line(
            Offset(x, y),
            Offset(x + 92, y - 11),
            const Color(0x88bcfaff),
            3,
          );
        }
      }
    }
    for (int i = front ? 0 : 1; i < 60; i += 2) {
      final x = (i * 137.0) % 506;
      final f = (t * (1 + i % 3 * .25) + i * .37) % 1;
      if (w.rain > 0 && i < 60 * w.rain) {
        final drift = w.wind * 120;
        final o = Offset((x + drift * f) % 512, 455 * f);
        line(
          o,
          o + Offset(drift * .055, 12 + w.rain * 15),
          ice.withValues(alpha: front ? 0.45 : .74),
          2.6,
        );
        if (i % 5 == 0) {
          final base = Offset((x + drift) % 512, 448 + i % 21.toDouble());
          c.drawOval(
            Rect.fromCenter(center: base, width: 90 * f, height: 17 * f),
            pen
              ..color = ice.withValues(alpha: .7 * (1 - f))
              ..style = PaintingStyle.stroke,
          );
          for (final sign in [-1, 1]) {
            dot(
              base + Offset(sign * 28 * f, -90 * f * (1 - f)),
              3 * (1 - f),
              ice,
            );
          }
        }
      }
      if (w.snow || w.mood == CharacterMood.shivering) {
        final o = Offset(
          x + 12 * sin(t * pi + i),
          ((t / 6 + i * .37) % 1) * 512,
        );
        for (int j = 0; j < 3; j++) {
          final d = Offset.fromDirection(
            t * pi / 3 + j * pi / 3,
            3 + i % 5 + hit * 5,
          );
          line(o - d, o + d, Colors.white70, 1.8);
        }
      }
    }
    if (front) {
      if (w.mood == CharacterMood.shivering) {
        mist(
          Offset(256, 306 + 64 * (t % 2) / 2),
          24 + 20 * (t % 2),
          Colors.white.withValues(alpha: .35 * sin(pi * (t % 2) / 2)),
        );
      }
      if (w.mood == CharacterMood.stormAlert) {
        final pulse = pow(max(0.0, cos(t * pi / 2)), 32).toDouble();
        mist(const Offset(398, 182), 92, ice.withValues(alpha: .62 * pulse));
        mist(
          const Offset(120, 197),
          74,
          Colors.amber.withValues(alpha: .5 * pulse),
        );
      }
      if (w.mood == CharacterMood.umbrellaReady) {
        for (var i = 0; i < 4; i++) {
          final f = (t + i * .25) % 1;
          final o = Offset(457 + i * 4.0 + hit * 22, 159 + 111 * f * f);
          line(
            o,
            o + Offset(hit * 5, 9),
            ice.withValues(alpha: .8 * (1 - f)),
            4,
          );
        }
      }
      if (w.mood == CharacterMood.sweating || w.rain > 0) {
        for (int i = 0; i < 6; i++) {
          final f = (t * .5 + i * .27) % 1;
          final o = Offset(
            i.isEven ? 174.0 + i * 3 : 344.0 - i * 3,
            216 + 100 * f,
          );
          final color = ice.withValues(alpha: .8 * sin(pi * f));
          line(o, o - const Offset(0, 9), color, 2);
          dot(o, 4, color);
        }
      }
      if (w.rain > 0) {
        for (int i = 0; i < 9; i++) {
          final f = (t + i * .23) % 1;
          final o = Offset(
            38 + i * 55.0 + hit * 30 * sin(i.toDouble()),
            420 - f * 96 - hit * 60,
          );
          c.drawCircle(
            o,
            3 + i % 6.toDouble(),
            pen
              ..style = PaintingStyle.stroke
              ..strokeWidth = 2
              ..color = ice.withValues(alpha: .65 * sin(f * pi)),
          );
        }
      }
    }
  }
}
