import 'dart:convert';

import 'package:flutter_weather_app_v2/models/weather_snapshot.dart';
import 'package:http/http.dart' as http;

class WeatherApiKeyMissingException implements Exception {
  const WeatherApiKeyMissingException();
}

class WeatherRepository {
  final http.Client _client;
  final String _apiKey;

  const WeatherRepository({required http.Client client, required String apiKey})
    : _client = client,
      _apiKey = apiKey;

  Future<WeatherSnapshot> fetchWeather(String city) async {
    if (_apiKey.isEmpty) {
      throw const WeatherApiKeyMissingException();
    }

    final response = await _client.get(
      Uri.https('api.weatherapi.com', '/v1/forecast.json', {
        'key': _apiKey,
        'days': '3',
        'q': city.trim(),
      }),
    );

    if (response.statusCode != 200) {
      throw http.ClientException(
        'WeatherAPI request failed with status ${response.statusCode}.',
      );
    }

    final decoded = json.decode(response.body);
    if (decoded is! Map) {
      throw const FormatException('WeatherAPI returned an invalid response.');
    }

    return WeatherSnapshot.fromJson(Map<String, dynamic>.from(decoded));
  }

  Future<List<Map<String, dynamic>>> searchCities(String query) async {
    if (_apiKey.isEmpty || query.trim().length < 2) {
      return const [];
    }

    final response = await _client.get(
      Uri.https('api.weatherapi.com', '/v1/search.json', {
        'key': _apiKey,
        'q': query.trim(),
      }),
    );

    if (response.statusCode != 200) {
      throw http.ClientException(
        'City search failed with status ${response.statusCode}.',
      );
    }

    final decoded = json.decode(response.body);
    if (decoded is! List) {
      throw const FormatException('WeatherAPI returned invalid city data.');
    }

    return decoded
        .whereType<Map>()
        .map((city) => Map<String, dynamic>.from(city))
        .take(8)
        .toList();
  }
}
