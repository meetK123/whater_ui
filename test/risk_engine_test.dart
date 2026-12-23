import 'package:flutter_test/flutter_test.dart';
import 'package:skep_weather/core/models/weather_models.dart';
import 'package:skep_weather/domain/risk_engine.dart';

void main() {
  ({RiskTier tier, CharacterMood mood}) classify({
    int rain = 0,
    double gust = 0,
    double temp = 24,
    int code = 0,
    bool alert = false,
  }) => RiskEngine.classify(
    precipitationProbability: rain,
    windGustsKph: gust,
    temperatureC: temp,
    weatherCode: code,
    severeAlert: alert,
  );

  test('temperature changes mood at inclusive boundaries', () {
    expect(classify(temp: 14).mood, CharacterMood.shivering);
    expect(classify(temp: 14.1).mood, CharacterMood.sunnyChill);
    expect(classify(temp: 31.9).mood, CharacterMood.sunnyChill);
    expect(classify(temp: 32), (
      tier: RiskTier.chill,
      mood: CharacterMood.sweating,
    ));
  });
  test('rain thresholds override temperature', () {
    expect(classify(rain: 39).tier, RiskTier.chill);
    expect(classify(rain: 40, temp: 35), (
      tier: RiskTier.uncertain,
      mood: CharacterMood.umbrellaReady,
    ));
    expect(classify(rain: 74).tier, RiskTier.uncertain);
    expect(classify(rain: 75, gust: 35).tier, RiskTier.severe);
  });
  test('gusts take priority over moderate rain', () {
    expect(classify(gust: 34.9).tier, RiskTier.chill);
    expect(classify(gust: 35, rain: 45), (
      tier: RiskTier.uncertain,
      mood: CharacterMood.windBlown,
    ));
    expect(classify(gust: 54.9).tier, RiskTier.uncertain);
    expect(classify(gust: 55).tier, RiskTier.severe);
  });
  test('thunder and severe warnings independently trigger storm alert', () {
    const storm = (tier: RiskTier.severe, mood: CharacterMood.stormAlert);
    for (final code in [95, 96, 99]) {
      expect(classify(code: code), storm);
    }
    expect(classify(alert: true), storm);
  });
}
