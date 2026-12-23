import 'package:flutter_test/flutter_test.dart';
import 'package:skep_weather/app.dart';
import 'package:skep_weather/ui/state/preview_data.dart';

void main() {
  testWidgets('SkepWeather home renders probability gauge and timeline',
      (tester) async {
    await tester.pumpWidget(
      SkepWeatherApp(
        repository: PreviewWeatherRepository(),
        quoteBank: PreviewQuoteBank(),
        preferences: PreviewPreferences(),
        notifications: PreviewNotificationScheduler(),
      ),
    );

    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump(const Duration(milliseconds: 600));

    expect(find.text('Mumbai'), findsOneWidget);
    expect(find.text('RAIN PROBABILITY'), findsOneWidget);
    expect(find.text('TIMELINE SCRUBBER'), findsOneWidget);
  });
}
