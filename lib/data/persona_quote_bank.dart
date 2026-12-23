import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../core/constants/app_constants.dart';
import '../core/interfaces/weather_contracts.dart';
import '../core/models/persona_models.dart';
import '../core/models/weather_models.dart';

class PersonaQuoteBank implements QuoteBankContract {
  PersonaQuoteBank({AssetBundle? bundle}) : _bundle = bundle ?? rootBundle;
  final AssetBundle _bundle;
  Future<void>? _loading;
  final _lines = <(PersonaId, RiskTier, CharacterMood), String>{};

  @override
  Future<void> ensureLoaded() => _loading ??= _load();

  Future<void> _load() async {
    try {
      final data = jsonDecode(
        await _bundle.loadString(AppConstants.quotesJsonPath),
      );
      for (final persona in PersonaId.values) {
        for (final tier in RiskTier.values) {
          for (final mood in CharacterMood.values) {
            final line = data[persona.name]?[tier.name]?[mood.name];
            if (line is String && line.isNotEmpty) {
              _lines[(persona, tier, mood)] = line;
            }
          }
        }
      }
    } on FlutterError {
      // Asset may be unavailable in a background engine.
    } on FormatException {
      // Keep the built-in messages if the bundle is malformed.
    }
  }

  @override
  PersonaLine pickLine({
    required PersonaId personaId,
    required RiskTier riskTier,
    required CharacterMood mood,
    int? precipitationProbability,
    double? temperatureC,
  }) {
    final profile = PersonaProfile.byId(personaId);
    final fallback = switch (riskTier) {
      RiskTier.severe => 'Check local warnings and postpone outdoor plans.',
      RiskTier.uncertain =>
        'Conditions may change. Check again before heading out.',
      RiskTier.chill => 'Things look calm. Enjoy the day!',
    };
    final template = _lines[(personaId, riskTier, mood)] ?? fallback;
    final missing =
        (temperatureC == null && template.contains('{temp}')) ||
        (precipitationProbability == null && template.contains('{rain}'));
    return PersonaLine(
      personaId: personaId,
      tier: riskTier,
      mood: mood,
      headline: '${profile.shortName} • ${riskTier.label}',
      text: missing
          ? fallback
          : template
                .replaceAll('{temp}', '${temperatureC?.round()}°C')
                .replaceAll('{rain}', '$precipitationProbability%'),
    );
  }
}
