class WeatherSnapshot {
  final String locationName;
  final DateTime localTime;
  final String condition;
  final num temperatureC;
  final num windSpeedKph;
  final num humidity;
  final num cloud;
  final List<Map<String, dynamic>> hourlyForecast;
  final List<Map<String, dynamic>> dailyForecast;

  const WeatherSnapshot({
    required this.locationName,
    required this.localTime,
    required this.condition,
    required this.temperatureC,
    required this.windSpeedKph,
    required this.humidity,
    required this.cloud,
    required this.hourlyForecast,
    required this.dailyForecast,
  });

  factory WeatherSnapshot.fromJson(Map<String, dynamic> json) {
    final location = Map<String, dynamic>.from(json['location'] as Map);
    final current = Map<String, dynamic>.from(json['current'] as Map);
    final forecast = Map<String, dynamic>.from(json['forecast'] as Map);
    final days = List<Map<String, dynamic>>.from(
      (forecast['forecastday'] as List).map(
        (day) => Map<String, dynamic>.from(day as Map),
      ),
    );

    if (days.isEmpty) {
      throw const FormatException('WeatherAPI returned no forecast days.');
    }

    final firstDay = days.first;
    final currentCondition = Map<String, dynamic>.from(
      current['condition'] as Map,
    );

    return WeatherSnapshot(
      locationName: location['name'] as String,
      localTime: DateTime.parse(location['localtime'] as String),
      condition: currentCondition['text'] as String,
      temperatureC: current['temp_c'] as num,
      windSpeedKph: current['wind_kph'] as num,
      humidity: current['humidity'] as num,
      cloud: current['cloud'] as num,
      hourlyForecast: List<Map<String, dynamic>>.from(
        (firstDay['hour'] as List).map(
          (hour) => Map<String, dynamic>.from(hour as Map),
        ),
      ),
      dailyForecast: days,
    );
  }
}
