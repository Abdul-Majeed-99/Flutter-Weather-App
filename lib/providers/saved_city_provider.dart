import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_weather_app_v2/models/saved_city.dart';
import 'package:flutter_weather_app_v2/services/saved_city_repository.dart';

final savedCityRepositoryProvider = Provider<SavedCityRepository>(
  (ref) => SavedCityRepository(),
);

final savedCitiesProvider = FutureProvider<List<SavedCity>>(
  (ref) => ref.watch(savedCityRepositoryProvider).getSavedCities(),
);
