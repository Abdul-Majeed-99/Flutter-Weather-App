import 'dart:convert';

import 'package:flutter_weather_app_v2/services/weather_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  test('fetchWeather maps current conditions and forecasts', () async {
    final client = MockClient((request) async {
      expect(request.url.queryParameters['q'], 'Paris');
      expect(request.url.queryParameters['key'], 'test-key');
      return http.Response(
        jsonEncode({
          'location': {'name': 'Paris', 'localtime': '2026-12-11 13:15'},
          'current': {
            'condition': {'text': 'Partly cloudy'},
            'temp_c': 12.5,
            'wind_kph': 8.0,
            'humidity': 70,
            'cloud': 40,
          },
          'forecast': {
            'forecastday': [
              {
                'date': '2026-12-11',
                'day': {
                  'maxtemp_c': 14,
                  'mintemp_c': 8,
                  'condition': {'text': 'Partly cloudy'},
                },
                'hour': [
                  {
                    'time': '2026-12-11 14:00',
                    'temp_c': 13.0,
                    'condition': {'text': 'Sunny'},
                  },
                ],
              },
            ],
          },
        }),
        200,
      );
    });
    addTearDown(client.close);

    final weather = await WeatherRepository(
      client: client,
      apiKey: 'test-key',
    ).fetchWeather('Paris');

    expect(weather.locationName, 'Paris');
    expect(weather.condition, 'Partly cloudy');
    expect(weather.temperatureC, 12.5);
    expect(weather.hourlyForecast, hasLength(1));
    expect(weather.dailyForecast, hasLength(1));
  });

  test('fetchWeather reports when the API key is missing', () async {
    final client = MockClient((_) async => http.Response('{}', 200));
    addTearDown(client.close);

    await expectLater(
      WeatherRepository(client: client, apiKey: '').fetchWeather('Paris'),
      throwsA(isA<WeatherApiKeyMissingException>()),
    );
  });
}
