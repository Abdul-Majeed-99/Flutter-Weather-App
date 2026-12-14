class WeatherHistoryEntry {
  final String city;
  final DateTime date;
  final num temperatureC;
  final String condition;

  const WeatherHistoryEntry({
    required this.city,
    required this.date,
    required this.temperatureC,
    required this.condition,
  });

  factory WeatherHistoryEntry.fromMap(Map<String, dynamic> data) {
    return WeatherHistoryEntry(
      city: data['city'] as String,
      date: DateTime.parse(data['date'] as String),
      temperatureC: data['temperatureC'] as num,
      condition: data['condition'] as String,
    );
  }
}
