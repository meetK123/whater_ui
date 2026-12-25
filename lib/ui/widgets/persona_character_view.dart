import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:rive/rive.dart' as rive;

import '../../core/constants/app_constants.dart';
import '../../core/models/persona_models.dart';
import '../../core/models/weather_models.dart';
import '../theme/app_theme.dart';

part 'weather_motion.dart';

class PersonaCharacterView extends StatefulWidget {
  const PersonaCharacterView({
    super.key,
    required this.persona,
    required this.mood,
    required this.tier,
    this.size = 180,
    this.gusts = 0,
    this.rainChance = 0,
    this.weatherCode = 0,
    this.hourOfDay = 12,
  });
  final PersonaProfile persona;
  final CharacterMood mood;
  final RiskTier tier;
  final double size, gusts;
  final int rainChance, weatherCode, hourOfDay;
  @override
  State<PersonaCharacterView> createState() => _PersonaCharacterViewState();
}

class _PersonaCharacterViewState extends State<PersonaCharacterView> {
  Offset tilt = Offset.zero;
  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.disableAnimationsOf(context);
    final mood =
        widget.tier == RiskTier.severe && widget.mood != CharacterMood.shivering
        ? CharacterMood.stormAlert
        : widget.mood;
    final code = widget.weatherCode;
    final snow = code >= 71 && code <= 77 || code == 85 || code == 86;
    final wet =
        code >= 51 && code <= 67 || code >= 80 && code <= 82 || code >= 95;
    final rain = snow
        ? 0.0
        : wet
        ? ([55, 65, 67, 82, 95, 96, 99].contains(code) ? 1.0 : 0.55)
        : mood == CharacterMood.umbrellaReady ||
              widget.rainChance >= AppConstants.uncertainRainThreshold
        ? 0.32
        : 0.0;
    final wind = max(
      mood == CharacterMood.windBlown ? 0.65 : 0.0,
      (widget.gusts / AppConstants.severeWindGustKph).clamp(0.0, 1.0),
    );
    final glow = switch (mood) {
      CharacterMood.stormAlert => const Color(0xffff5e6c),
      CharacterMood.sweating => const Color(0xffffb547),
      CharacterMood.shivering => const Color(0xff9be7ff),
      _ => AppTheme.accentForTier(widget.tier),
    };
    return Semantics(
      label: '${widget.persona.name} feeling ${mood.name}',
      child: SizedBox.square(
        dimension: widget.size,
        child: GestureDetector(
          onPanUpdate: still
              ? null
              : (d) => setState(
                  () => tilt = Offset(
                    (tilt.dx + d.delta.dx).clamp(-40, 40),
                    (tilt.dy + d.delta.dy).clamp(-32, 32),
                  ),
                ),
          onPanEnd: (_) => setState(() => tilt = Offset.zero),
          onPanCancel: () => setState(() => tilt = Offset.zero),
          child: TweenAnimationBuilder<Offset>(
            tween: Tween(end: still ? Offset.zero : tilt),
            duration: Duration(milliseconds: still ? 0 : 160),
            builder: (_, v, child) => Transform(
              alignment: Alignment.center,
              transform: Matrix4.identity()
                ..setEntry(3, 2, .0014)
                ..rotateY(-v.dx * .008)
                ..rotateX(v.dy * .008),
              child: child,
            ),
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  colors: [
                    glow.withValues(alpha: .34),
                    Color(widget.persona.accentColorValue)
                        .withValues(alpha: .12),
                    Colors.transparent,
                  ],
                ),
              ),
              child: AnimatedSwitcher(
                duration: Duration(milliseconds: still ? 0 : 360),
                child: _Scene(
                  key: ValueKey((mood, still)),
                  mood: mood,
                  still: still,
                  rain: rain,
                  wind: wind,
                  fog: code == 45 || code == 48,
                  snow: snow,
                  cloudy: code == 2 || code == 3,
                  night: widget.hourOfDay < 6 || widget.hourOfDay >= 19,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Scene extends StatefulWidget {
  const _Scene({
    super.key,
    required this.mood,
    required this.still,
    required this.rain,
    required this.wind,
    required this.fog,
    required this.snow,
    required this.cloudy,
    required this.night,
  });
  final CharacterMood mood;
  final bool still, fog, snow, cloudy, night;
  final double rain, wind;
  @override
  State<_Scene> createState() => _SceneState();
}

class _SceneState extends State<_Scene> with TickerProviderStateMixin {
  late final clock = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 24),
  );
  late final tap = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 850),
  );
  late final String asset =
      'assets/characters/bot_${switch (widget.mood) {
        CharacterMood.sweating => 'heatwave',
        CharacterMood.shivering => 'freezing',
        CharacterMood.umbrellaReady => 'rainy',
        CharacterMood.stormAlert => 'stormy',
        _ => 'chill',
      }}.png';
  rive.File? file;
  rive.RiveWidgetController? controller;
  rive.ViewModelInstance? model;
  int previous = 0;
  static const rig = 'assets/rive/best_friend.riv';
  static final available = AssetManifest.loadFromAssetBundle(rootBundle)
      .then((m) => m.listAssets().contains(rig));
  Future<void> load() async {
    try {
      if (!await available || !mounted) return;
      await rive.RiveNative.init();
      final f = await rive.File.asset(rig, riveFactory: rive.Factory.flutter);
      if (f == null) return;
      if (!mounted) {
        f.dispose();
        return;
      }
      file = f;
      final c = controller = rive.RiveWidgetController(f);
      model = c.dataBind(rive.DataBind.auto());
      final mood = model!.number('mood')!;
      mood.value = const [
        CharacterMood.sunnyChill,
        CharacterMood.sweating,
        CharacterMood.umbrellaReady,
        CharacterMood.stormAlert,
        CharacterMood.shivering,
        CharacterMood.windBlown,
      ].indexOf(widget.mood).toDouble();
      mood.dispose();
      final root = c.artboard.component('BotRoot')!;
      final left = c.artboard.component('ArmLeft')!;
      final right = c.artboard.component('ArmRight')!;
      clock.addListener(() {
        final now = clock.lastElapsedDuration!.inMicroseconds;
        c.stateMachine.advanceAndApply(((now - previous) / 1e6).clamp(0, .05));
        previous = now;
        pose = (
          x: root.x - 250,
          y: root.y - 246,
          angle: root.rotation,
          left: left.rotation - .72,
          right: right.rotation + .55,
        );
      });
    } catch (e) {
      debugPrint('Weather rig unavailable: $e');
    }
  }

  ({double x, double y, double angle, double left, double right})? pose;
  @override
  void initState() {
    super.initState();
    if (!widget.still) {
      clock.repeat();
      load();
    }
  }

  @override
  void dispose() {
    clock.dispose();
    tap.dispose();
    model?.dispose();
    controller?.dispose();
    file?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.still) return Image.asset(asset, excludeFromSemantics: true);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => tap.forward(from: 0),
      child: RepaintBoundary(
        child: ClipRect(
          child: FittedBox(
            child: SizedBox.square(
              dimension: 512,
              child: AnimatedBuilder(
                animation: Listenable.merge([clock, tap]),
                child: Image.asset(
                  asset,
                  excludeFromSemantics: true,
                  fit: BoxFit.fill,
                ),
                builder: (_, image) => _frame(this, image!),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
