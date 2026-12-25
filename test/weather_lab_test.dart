import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skep_weather/app.dart';
import 'package:skep_weather/ui/state/preview_data.dart';
import 'package:skep_weather/ui/widgets/weather_lab.dart';
import 'package:skep_weather/core/models/weather_models.dart';

class Offline extends PreviewWeatherRepository {
  @override
  Future<WeatherSnapshot?> loadCachedWeather() async => null;
  @override
  Future<WeatherSnapshot> fetchLatestWeather({
    bool forceLocationRefresh = false,
  }) async => throw Exception('offline');
}

void main() {
  test('all presets have complete 24-hour forecasts and match their initial conditions', () {
    expect(WeatherPreset.values.length, 13);
    for (final preset in WeatherPreset.values) {
      final s = preset.forecast(DateTime(2026, 6, 3));
      expect(s.hourly.length, 24);
      expect(s.currentPrecipProbability, preset.chance);
      expect(s.hourly.first.temperatureC, preset.temp);
      for (final h in s.hourly) {
        expect([
          h.visibilityKm,
          h.humidity,
          h.cloudCover,
          h.precipitationMm,
        ], everyElement(isNotNull));
        expect(h.precipitationProbability, inInclusiveRange(0, 100));
      }
    }
    expect(
      WeatherPreset.snow.forecast(DateTime.now()).mood,
      CharacterMood.shivering,
    );
  });
  for (final offline in [false, true]) {
    testWidgets('switch and exit simulation, offline=$offline', (tester) async {
      tester.view.physicalSize = const Size(360, 780);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        SkepWeatherApp(
          repository: offline ? Offline() : PreviewWeatherRepository(),
          quoteBank: PreviewQuoteBank(),
          preferences: PreviewPreferences(),
          notifications: PreviewNotificationScheduler(),
        ),
      );
      Future<void> frames() async {
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 650));
        await tester.pump(const Duration(milliseconds: 600));
      }

      await frames();
      if (!offline) {
        tester.widget<Slider>(find.byType(Slider)).onChanged!(3);
        await frames();
        expect(find.text('Unavailable'), findsNWidgets(4));
      }
      for (final preset
          in offline
              ? [WeatherPreset.light, WeatherPreset.night]
              : WeatherPreset.values) {
        final label = preset.label;
        await tester.tap(find.byTooltip('Weather Lab'));
        await frames();
        final option = find.widgetWithText(ListTile, label);
        await tester.scrollUntilVisible(
          option,
          190,
          scrollable: find
              .descendant(
                of: find.byType(ListView),
                matching: find.byType(Scrollable),
              )
              .last,
        );
        await Scrollable.ensureVisible(tester.element(option), alignment: 0.5);
        await tester.pump();
        await tester.tap(option);
        await frames();
        expect(find.text('Testing Mode · $label'), findsOneWidget);
        expect(tester.widget<Slider>(find.byType(Slider)).max, 23);
        expect(find.text('${preset.humidity.round()}%'), findsWidgets);
        expect(tester.takeException(), isNull);
      }
      await tester.ensureVisible(find.text('Humidity'));
      await tester.pump();
      await tester.tap(find.text('Humidity'));
      await frames();
      expect(find.textContaining('Relative humidity'), findsOneWidget);
      Navigator.of(tester.element(find.textContaining('Relative humidity')))
          .pop();
      await frames();
      await tester.tap(find.text('Return to Live Weather'));
      await frames();
      if (offline) {
        expect(find.textContaining('Forecast unavailable'), findsOneWidget);
      } else {
        expect(find.text('Mumbai'), findsOneWidget);
        expect(tester.widget<Slider>(find.byType(Slider)).value, 3);
      }
    });
  }
}
