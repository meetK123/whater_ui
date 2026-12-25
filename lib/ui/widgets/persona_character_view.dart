import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../core/models/persona_models.dart';
import '../../core/models/weather_models.dart';
import '../theme/app_theme.dart';

/// Displays the 3D-style Orb Bot character state matching the active weather mood
/// with smooth cross-fades, interactive 3D tilt, ambient glow, and living motion.
///
/// Assets live in `assets/characters/`:
/// - `bot_chill.png`    (sunnyChill / windBlown)
/// - `bot_heatwave.png` (sweating)
/// - `bot_rainy.png`    (umbrellaReady)
/// - `bot_stormy.png`   (stormAlert)
/// - `bot_freezing.png` (shivering)
class PersonaCharacterView extends StatefulWidget {
  const PersonaCharacterView({
    super.key,
    required this.persona,
    required this.mood,
    required this.tier,
    this.size = 180,
  });

  final PersonaProfile persona;
  final CharacterMood mood;
  final RiskTier tier;
  final double size;

  @override
  State<PersonaCharacterView> createState() => _PersonaCharacterViewState();
}

class _PersonaCharacterViewState extends State<PersonaCharacterView> {
  double _tiltX = 0;
  double _tiltY = 0;

  String _assetForMood(CharacterMood mood, RiskTier tier) {
    if (tier == RiskTier.severe || mood == CharacterMood.stormAlert) {
      return 'assets/characters/bot_stormy.png';
    }
    return switch (mood) {
      CharacterMood.sweating => 'assets/characters/bot_heatwave.png',
      CharacterMood.umbrellaReady => 'assets/characters/bot_rainy.png',
      CharacterMood.stormAlert => 'assets/characters/bot_stormy.png',
      CharacterMood.shivering => 'assets/characters/bot_freezing.png',
      CharacterMood.windBlown => 'assets/characters/bot_rainy.png',
      CharacterMood.sunnyChill => 'assets/characters/bot_chill.png',
    };
  }

  Color _glowForMood(CharacterMood mood, RiskTier tier) {
    if (tier == RiskTier.severe || mood == CharacterMood.stormAlert) {
      return const Color(0xFFFF5E6C);
    }
    return switch (mood) {
      CharacterMood.sweating => const Color(0xFFFFB547),
      CharacterMood.shivering => const Color(0xFF9BE7FF),
      CharacterMood.umbrellaReady ||
      CharacterMood.windBlown ||
      CharacterMood.sunnyChill =>
        AppTheme.accentForTier(tier),
      CharacterMood.stormAlert => const Color(0xFFFF5E6C),
    };
  }

  @override
  Widget build(BuildContext context) {
    final assetPath = _assetForMood(widget.mood, widget.tier);
    final glowColor = _glowForMood(widget.mood, widget.tier);
    final personaAccent = Color(widget.persona.accentColorValue);

    Widget bot = Stack(
      alignment: Alignment.center,
      children: [
        // Ambient radial mood glow behind the bot
        AnimatedContainer(
          duration: const Duration(milliseconds: 450),
          width: widget.size * 0.96,
          height: widget.size * 0.96,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: [
                glowColor.withValues(alpha: 0.34),
                personaAccent.withValues(alpha: 0.12),
                Colors.transparent,
              ],
            ),
          ),
        ),
        // Ground hover shadow
        Positioned(
          bottom: widget.size * 0.04,
          child: Container(
            width: widget.size * 0.44,
            height: widget.size * 0.07,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(100),
              gradient: RadialGradient(
                colors: [
                  Colors.black.withValues(alpha: 0.45),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        ),
        // Smooth cross-fading 3D-style character image
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 360),
          switchInCurve: Curves.easeOutBack,
          switchOutCurve: Curves.easeIn,
          transitionBuilder: (child, animation) {
            return FadeTransition(
              opacity: animation,
              child: ScaleTransition(
                scale: Tween<double>(begin: 0.88, end: 1.0).animate(animation),
                child: child,
              ),
            );
          },
          child: Image.asset(
            assetPath,
            key: ValueKey(assetPath),
            width: widget.size,
            height: widget.size,
            fit: BoxFit.contain,
            filterQuality: FilterQuality.high,
          ),
        ),
      ],
    );

    // Expressive mood-driven motion
    switch (widget.mood) {
      case CharacterMood.shivering:
        bot = bot
            .animate(onPlay: (c) => c.repeat(reverse: true))
            .moveX(begin: -3.2, end: 3.2, duration: 95.ms, curve: Curves.easeInOut);
      case CharacterMood.stormAlert:
        bot = bot
            .animate(onPlay: (c) => c.repeat(reverse: true))
            .shake(hz: 3.5, offset: const Offset(2.5, 1.5), duration: 680.ms);
      case CharacterMood.windBlown:
        bot = bot
            .animate(onPlay: (c) => c.repeat(reverse: true))
            .rotate(begin: -0.045, end: 0.055, duration: 950.ms, curve: Curves.easeInOut);
      case CharacterMood.sweating:
      case CharacterMood.umbrellaReady:
      case CharacterMood.sunnyChill:
        bot = bot
            .animate(onPlay: (c) => c.repeat(reverse: true))
            .moveY(begin: -5, end: 5, duration: 1900.ms, curve: Curves.easeInOutSine);
    }

    // Subtle interactive 3D tilt on touch/drag
    return Semantics(
      label: '${widget.persona.name} feeling ${widget.mood.name}',
      child: GestureDetector(
        onPanUpdate: (details) {
          setState(() {
            _tiltY = (_tiltY - details.delta.dx * 0.008).clamp(-0.35, 0.35);
            _tiltX = (_tiltX + details.delta.dy * 0.008).clamp(-0.28, 0.28);
          });
        },
        onPanEnd: (_) => setState(() {
          _tiltX = 0;
          _tiltY = 0;
        }),
        onPanCancel: () => setState(() {
          _tiltX = 0;
          _tiltY = 0;
        }),
        child: TweenAnimationBuilder<Offset>(
          tween: Tween<Offset>(
            begin: Offset.zero,
            end: Offset(_tiltX, _tiltY),
          ),
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
          builder: (context, offset, child) {
            final matrix = Matrix4.identity()
              ..setEntry(3, 2, 0.0014)
              ..rotateX(offset.dx)
              ..rotateY(offset.dy);
            return Transform(
              alignment: Alignment.center,
              transform: matrix,
              child: child,
            );
          },
          child: SizedBox(
            width: widget.size,
            height: widget.size,
            child: bot,
          ),
        ),
      ),
    );
  }
}
