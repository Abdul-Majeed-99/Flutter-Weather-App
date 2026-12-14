// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility that Flutter provides. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_weather_app_v2/components/hourly_forecast_card.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_weather_app_v2/main.dart';
import 'package:flutter_weather_app_v2/models/weather_history_entry.dart';
import 'package:flutter_weather_app_v2/providers/weather_history_provider.dart';
import 'package:flutter_weather_app_v2/ui/weather_calendar_page.dart';

void main() {
  testWidgets('weather app launches without an API key', (tester) async {
    tester.view.physicalSize = const Size(800, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const ProviderScope(child: MyApp()));
    await tester.pumpAndSettle();

    expect(
      find.text('Configure WEATHER_API_KEY to load weather.'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('weather calendar explains when Firebase is not configured', (
    tester,
  ) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: WeatherCalendarPage(city: 'Paris', dailyForecast: []),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('Connect Firebase'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('calendar refresh reloads saved weather history', (tester) async {
    final now = DateTime.now();
    final query = WeatherHistoryMonth(
      city: 'Islamabad',
      year: now.year,
      month: now.month,
    );
    var requestCount = 0;

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          weatherHistoryMonthProvider(query).overrideWith((ref) async {
            requestCount++;
            return const <WeatherHistoryEntry>[];
          }),
        ],
        child: const MaterialApp(
          home: WeatherCalendarPage(city: 'Islamabad', dailyForecast: []),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(requestCount, 1);

    await tester.tap(find.byTooltip('Refresh history'));
    await tester.pumpAndSettle();

    expect(requestCount, 2);
    expect(tester.takeException(), isNull);
  });

  testWidgets('hourly forecast card opens weather details when tapped', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: HourlyForecastCard(
              forecastTime: DateTime(2026, 1, 4, 2),
              condition: 'Clear',
              iconAsset: 'assets/clear.png',
              temperatureC: 12.4,
              windSpeedKph: 15,
              humidity: 70,
              chanceOfRain: 20,
              isCurrentHour: false,
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('02:00'));
    await tester.pumpAndSettle();

    expect(find.text('Sunday, 2:00 AM'), findsOneWidget);
    expect(find.text('Clear'), findsOneWidget);
    expect(find.text('12°C'), findsOneWidget);
    expect(find.text('Wind: 15 km/h'), findsOneWidget);
    expect(find.text('Humidity: 70%'), findsOneWidget);
    expect(find.text('Chance of rain: 20%'), findsOneWidget);
  });

  testWidgets('current hour card uses readable text on its white highlight', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: HourlyForecastCard(
              forecastTime: DateTime(2026, 1, 4, 18),
              condition: 'Cloudy',
              iconAsset: 'assets/cloud.png',
              temperatureC: 11,
              windSpeedKph: 9,
              humidity: 39,
              chanceOfRain: 0,
              isCurrentHour: true,
            ),
          ),
        ),
      ),
    );

    final timeLabel = tester.widget<Text>(find.text('18:00'));
    final temperatureLabel = tester.widget<Text>(find.text('11'));
    expect(timeLabel.style?.color, const Color(0xff205cf1));
    expect(temperatureLabel.style?.color, const Color(0xff205cf1));
    expect(tester.takeException(), isNull);
  });
}
