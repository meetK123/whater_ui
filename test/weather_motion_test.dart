import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skep_weather/core/models/persona_models.dart';
import 'package:skep_weather/core/models/weather_models.dart';
import 'package:skep_weather/ui/widgets/persona_character_view.dart';

void main() {
  testWidgets(
    'Weather portraits react to forecast changes and reduced motion',
    (tester) async {
      Widget scene(CharacterMood mood, {bool still = false}) => MediaQuery(
        data: MediaQueryData(disableAnimations: still),
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: Center(
            child: PersonaCharacterView(
              persona: PersonaProfile.sarcasticBestFriend,
              mood: mood,
              tier: RiskTier.chill,
              gusts: mood == CharacterMood.stormAlert ? 70 : 0,
              weatherCode: mood == CharacterMood.umbrellaReady ? 65 : 45,
            ),
          ),
        ),
      );
      for (final mood in CharacterMood.values) {
        await tester.pumpWidget(scene(mood));
        await tester.pump(const Duration(milliseconds: 500));
        await tester.tap(find.byType(PersonaCharacterView));
        await tester.pump(const Duration(milliseconds: 400));
        expect(tester.takeException(), isNull);
      }
      await tester.pumpWidget(scene(CharacterMood.shivering, still: true));
      await tester.pumpAndSettle();
      expect(find.byType(Image), findsOneWidget);
      expect(tester.hasRunningAnimations, isFalse);
    },
  );
}
