import '../core/constants/app_constants.dart';
import '../core/models/weather_models.dart';

abstract final class RiskEngine {
  static ({RiskTier tier, CharacterMood mood}) classify({
    required int precipitationProbability,
    required double windGustsKph,
    required double temperatureC,
    required int weatherCode,
    bool severeAlert = false,
  }) {
    if (severeAlert ||
        AppConstants.thunderstormWmoCodes.contains(weatherCode) ||
        precipitationProbability >= AppConstants.severeRainThreshold ||
        windGustsKph >= AppConstants.severeWindGustKph) {
      return (tier: RiskTier.severe, mood: CharacterMood.stormAlert);
    }
    if (windGustsKph >= AppConstants.uncertainWindGustKph) {
      return (tier: RiskTier.uncertain, mood: CharacterMood.windBlown);
    }
    if (precipitationProbability >= AppConstants.uncertainRainThreshold) {
      return (tier: RiskTier.uncertain, mood: CharacterMood.umbrellaReady);
    }
    final mood = temperatureC >= AppConstants.hotTempThresholdC
        ? CharacterMood.sweating
        : temperatureC <= AppConstants.coldTempThresholdC
        ? CharacterMood.shivering
        : CharacterMood.sunnyChill;
    return (tier: RiskTier.chill, mood: mood);
  }
}
