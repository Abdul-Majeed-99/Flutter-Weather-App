import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

class HourlyForecastCard extends StatelessWidget {
  final DateTime forecastTime;
  final String condition;
  final String iconAsset;
  final num temperatureC;
  final num windSpeedKph;
  final int humidity;
  final int chanceOfRain;
  final bool isCurrentHour;

  const HourlyForecastCard({
    super.key,
    required this.forecastTime,
    required this.condition,
    required this.iconAsset,
    required this.temperatureC,
    required this.windSpeedKph,
    required this.humidity,
    required this.chanceOfRain,
    required this.isCurrentHour,
  });

  Future<void> _showDetails(BuildContext context) {
    return showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(DateFormat('EEEE, h:mm a').format(forecastTime)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(condition),
            const SizedBox(height: 8),
            Text('${temperatureC.round()}°C'),
            Text('Wind: ${windSpeedKph.round()} km/h'),
            Text('Humidity: $humidity%'),
            Text('Chance of rain: $chanceOfRain%'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const primaryColor = Color(0xff6b9dfc);
    const currentHourTextColor = Color(0xff205cf1);
    final textColor = isCurrentHour ? currentHourTextColor : Colors.white;
    final borderRadius = BorderRadius.circular(50);

    return Padding(
      padding: const EdgeInsets.only(right: 20),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: borderRadius,
          onTap: () => _showDetails(context),
          child: Ink(
            width: 65,
            padding: const EdgeInsets.symmetric(vertical: 15),
            decoration: BoxDecoration(
              color: isCurrentHour ? Colors.white : primaryColor,
              borderRadius: borderRadius,
              boxShadow: [
                BoxShadow(
                  offset: const Offset(0, 1),
                  blurRadius: 5,
                  color: primaryColor.withValues(alpha: .2),
                ),
              ],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  DateFormat('HH:mm').format(forecastTime),
                  style: TextStyle(
                    fontSize: 17,
                    color: textColor,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Image.asset(iconAsset, width: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      temperatureC.round().toString(),
                      style: TextStyle(
                        color: textColor,
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      'o',
                      style: TextStyle(
                        color: textColor,
                        fontWeight: FontWeight.w600,
                        fontSize: 17,
                        fontFeatures: [FontFeature.enable('sups')],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
