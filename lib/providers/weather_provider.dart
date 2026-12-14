import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_weather_app_v2/models/weather_snapshot.dart';
import 'package:flutter_weather_app_v2/services/weather_history_repository.dart';
import 'package:flutter_weather_app_v2/services/location_service.dart';
import 'package:flutter_weather_app_v2/services/weather_repository.dart';
import 'package:flutter_weather_app_v2/providers/weather_history_provider.dart';
import 'package:http/http.dart' as http;

final weatherRepositoryProvider = Provider<WeatherRepository>((ref) {
  final client = http.Client();
  ref.onDispose(client.close);
  return WeatherRepository(
    client: client,
    apiKey: const String.fromEnvironment('WEATHER_API_KEY'),
  );
});

final locationServiceProvider = Provider<LocationService>(
  (ref) => LocationService(),
);

final selectedCityProvider = NotifierProvider<SelectedCityController, String>(
  SelectedCityController.new,
);

class SelectedCityController extends Notifier<String> {
  @override
  String build() => 'London';

  void selectCity(String city) {
    state = city;
  }
}

final weatherProvider =
    AsyncNotifierProvider<WeatherController, WeatherSnapshot>(
      WeatherController.new,
    );

class WeatherController extends AsyncNotifier<WeatherSnapshot> {
  @override
  Future<WeatherSnapshot> build() async {
    final city = ref.watch(selectedCityProvider);
    final weather = await ref
        .watch(weatherRepositoryProvider)
        .fetchWeather(city);
    final historyRepository = ref.read(weatherHistoryRepositoryProvider);
    if (historyRepository.isConfigured) {
      unawaited(_saveWeatherHistory(weather, historyRepository));
    }
    return weather;
  }

  Future<void> _saveWeatherHistory(
    WeatherSnapshot weather,
    WeatherHistoryRepository repository,
  ) async {
    try {
      await repository
          .saveSnapshot(weather)
          .timeout(const Duration(seconds: 15));
      ref.read(weatherHistoryArchiveStatusProvider.notifier).setMessage(null);
    } on WeatherHistoryAuthenticationException {
      ref
          .read(weatherHistoryArchiveStatusProvider.notifier)
          .setMessage(
            'Weather loaded, but Firebase Anonymous sign-in is not enabled.',
          );
    } on FirebaseException catch (error) {
      ref
          .read(weatherHistoryArchiveStatusProvider.notifier)
          .setMessage(
            'Weather loaded, but history could not be saved: ${error.message ?? error.code}',
          );
    } on TimeoutException {
      ref
          .read(weatherHistoryArchiveStatusProvider.notifier)
          .setMessage(
            'Weather loaded, but saving history timed out. Check Firebase setup and connection.',
          );
    }
  }

  void searchCity(String city) {
    final query = city.trim();
    if (query.isEmpty) return;
    ref.read(selectedCityProvider.notifier).selectCity(query);
  }

  Future<void> useCurrentLocation() async {
    state = const AsyncLoading();
    try {
      final position = await ref
          .read(locationServiceProvider)
          .getCurrentPosition();
      ref
          .read(selectedCityProvider.notifier)
          .selectCity('${position.latitude},${position.longitude}');
    } on LocationAccessException catch (error, stackTrace) {
      state = AsyncError(error, stackTrace);
    }
  }

  void retry() {
    ref.invalidateSelf();
  }
}
