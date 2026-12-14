import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_weather_app_v2/weather_condition_asset.dart';

void main() {
  test('maps WeatherAPI rain-nearby condition to an available asset', () {
    expect(
      weatherConditionAssetName('Patchy rain nearby'),
      'patchyrainpossible.png',
    );
  });

  test('falls back to a supported asset for unknown conditions', () {
    expect(
      weatherConditionAssetName('Unknown weather condition'),
      'cloudy.png',
    );
  });
}
