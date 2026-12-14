import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_weather_app_v2/models/weather_history_entry.dart';
import 'package:flutter_weather_app_v2/services/weather_history_repository.dart';

final weatherHistoryRepositoryProvider = Provider<WeatherHistoryRepository>(
  (ref) => const WeatherHistoryRepository(),
);

final weatherHistoryMonthProvider =
    FutureProvider.family<List<WeatherHistoryEntry>, WeatherHistoryMonth>(
      (ref, query) => ref
          .watch(weatherHistoryRepositoryProvider)
          .getMonth(city: query.city, month: DateTime(query.year, query.month)),
    );

class WeatherHistoryMonth {
  final String city;
  final int year;
  final int month;

  const WeatherHistoryMonth({
    required this.city,
    required this.year,
    required this.month,
  });

  @override
  bool operator ==(Object other) =>
      other is WeatherHistoryMonth &&
      other.city == city &&
      other.year == year &&
      other.month == month;

  @override
  int get hashCode => Object.hash(city, year, month);
}

final weatherHistoryArchiveStatusProvider =
    NotifierProvider<WeatherHistoryArchiveStatus, String?>(
      WeatherHistoryArchiveStatus.new,
    );

class WeatherHistoryArchiveStatus extends Notifier<String?> {
  @override
  String? build() => null;

  void setMessage(String? message) {
    state = message;
  }
}
