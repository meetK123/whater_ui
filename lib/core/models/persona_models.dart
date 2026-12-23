import 'weather_models.dart';

/// Shared immutable persona models.
/// FROZEN CONTRACT (Phase 0): Do not modify without coordinating both tracks.
enum PersonaId {
  sarcasticBestFriend,
  dramaticNewsAnchor,
  desiUncle;

  static PersonaId fromName(String? value) {
    return PersonaId.values.firstWhere(
      (e) => e.name == value,
      orElse: () => PersonaId.sarcasticBestFriend,
    );
  }
}

class PersonaProfile {
  const PersonaProfile({
    required this.id,
    required this.name,
    required this.shortName,
    required this.tagline,
    required this.sampleLine,
    required this.riveAssetPath,
    required this.accentColorValue,
  });

  final PersonaId id;
  final String name;
  final String shortName;
  final String tagline;
  final String sampleLine;
  final String riveAssetPath;
  final int accentColorValue;

  static const PersonaProfile sarcasticBestFriend = PersonaProfile(
    id: PersonaId.sarcasticBestFriend,
    name: 'Sarcastic Best Friend',
    shortName: 'Bestie',
    tagline: 'Brutally honest, mildly supportive.',
    sampleLine:
        '38°C outside. Great day to melt into the pavement. Wear sunscreen, genius.',
    riveAssetPath: 'assets/rive/best_friend.riv',
    accentColorValue: 0xFF7CE7FF,
  );

  static const PersonaProfile dramaticNewsAnchor = PersonaProfile(
    id: PersonaId.dramaticNewsAnchor,
    name: 'Over-Dramatic News Anchor',
    shortName: 'Anchor',
    tagline: 'Every drizzle is breaking news.',
    sampleLine:
        'BREAKING: A 40% chance of light drizzle threatens to slightly dampen your shoes. Panic accordingly.',
    riveAssetPath: 'assets/rive/news_anchor.riv',
    accentColorValue: 0xFFFFB86B,
  );

  static const PersonaProfile desiUncle = PersonaProfile(
    id: PersonaId.desiUncle,
    name: 'Desi Uncle',
    shortName: 'Uncle',
    tagline: 'Unfiltered wisdom & jacket warnings.',
    sampleLine:
        'You want to go out in this wind without a jacket? Fine, don\'t blame me when you catch a cold.',
    riveAssetPath: 'assets/rive/desi_uncle.riv',
    accentColorValue: 0xFF8CFF9B,
  );

  static const List<PersonaProfile> all = [
    sarcasticBestFriend,
    dramaticNewsAnchor,
    desiUncle,
  ];

  static PersonaProfile byId(PersonaId id) {
    return all.firstWhere((p) => p.id == id, orElse: () => sarcasticBestFriend);
  }
}

class PersonaLine {
  const PersonaLine({
    required this.personaId,
    required this.tier,
    required this.mood,
    required this.headline,
    required this.text,
  });

  final PersonaId personaId;
  final RiskTier tier;
  final CharacterMood mood;
  final String headline;
  final String text;
}
