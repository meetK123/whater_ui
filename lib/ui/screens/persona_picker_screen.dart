import 'package:flutter/material.dart';

import '../../core/models/persona_models.dart';
import '../../core/models/weather_models.dart';
import '../theme/app_theme.dart';
import '../widgets/glass_card.dart';
import '../widgets/persona_character_view.dart';
import '../widgets/weather_background.dart';

class PersonaPickerScreen extends StatelessWidget {
  const PersonaPickerScreen({
    super.key,
    required this.selectedPersona,
    required this.onSelect,
  });

  final PersonaId selectedPersona;
  final ValueChanged<PersonaId> onSelect;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(title: const Text('Choose Your Narrator')),
      body: WeatherBackground(
        tier: RiskTier.chill,
        mood: CharacterMood.sunnyChill,
        hourOfDay: DateTime.now().hour,
        child: SafeArea(
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
            itemCount: PersonaProfile.all.length,
            separatorBuilder: (_, _) => const SizedBox(height: 16),
            itemBuilder: (context, index) {
              final persona = PersonaProfile.all[index];
              final isSelected = persona.id == selectedPersona;
              final accent = Color(persona.accentColorValue);

              return GestureDetector(
                onTap: () {
                  onSelect(persona.id);
                  Navigator.of(context).pop();
                },
                child: GlassCard(
                  enableBlur: false, // Smooth scrolling inside ListView
                  tintColor: isSelected
                      ? accent.withValues(alpha: 0.14)
                      : const Color(0x14FFFFFF),
                  borderColor: isSelected ? accent : AppTheme.glassBorder,
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      PersonaCharacterView(
                        persona: persona,
                        mood: index == 0
                            ? CharacterMood.sweating
                            : index == 1
                                ? CharacterMood.umbrellaReady
                                : CharacterMood.windBlown,
                        tier: index == 1 ? RiskTier.uncertain : RiskTier.chill,
                        size: 86,
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    persona.name,
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                      color: AppTheme.textPrimary,
                                    ),
                                  ),
                                ),
                                if (isSelected)
                                  Icon(Icons.check_circle_rounded,
                                      color: accent, size: 20),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              persona.tagline,
                              style: TextStyle(
                                fontSize: 12.5,
                                color: accent,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '"${persona.sampleLine}"',
                              style: const TextStyle(
                                fontSize: 12.5,
                                color: AppTheme.textSecondary,
                                height: 1.35,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
