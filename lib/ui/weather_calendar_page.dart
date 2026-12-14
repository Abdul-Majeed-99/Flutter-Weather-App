import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_weather_app_v2/models/weather_history_entry.dart';
import 'package:flutter_weather_app_v2/providers/weather_history_provider.dart';
import 'package:flutter_weather_app_v2/services/weather_history_repository.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

class WeatherCalendarPage extends ConsumerStatefulWidget {
  final String city;
  final List<Map<String, dynamic>> dailyForecast;

  const WeatherCalendarPage({
    super.key,
    required this.city,
    required this.dailyForecast,
  });

  @override
  ConsumerState<WeatherCalendarPage> createState() =>
      _WeatherCalendarPageState();
}

class _WeatherCalendarPageState extends ConsumerState<WeatherCalendarPage> {
  late DateTime _month;
  late DateTime _selectedDate;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _month = DateTime(now.year, now.month);
    _selectedDate = DateTime(now.year, now.month, now.day);
  }

  void _moveMonth(int offset) {
    setState(() {
      _month = DateTime(_month.year, _month.month + offset);
      _selectedDate = DateTime(_month.year, _month.month, 1);
    });
  }

  String _dateKey(DateTime date) => DateFormat('yyyy-MM-dd').format(date);

  @override
  Widget build(BuildContext context) {
    final historyProvider = weatherHistoryMonthProvider(
      WeatherHistoryMonth(
        city: widget.city,
        year: _month.year,
        month: _month.month,
      ),
    );
    final history = ref.watch(historyProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.city} weather history'),
        actions: [
          IconButton(
            tooltip: 'Refresh history',
            onPressed: history.isLoading
                ? null
                : () => ref.refresh(historyProvider),
            icon: history.isLoading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.refresh),
          ),
        ],
      ),
      body: history.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              error is WeatherHistoryNotConfiguredException
                  ? 'Connect Firebase to save and view weather history. See the Firebase setup steps in README.md.'
                  : error is WeatherHistoryAuthenticationException
                  ? 'Enable Anonymous sign-in in Firebase Authentication to use weather history.'
                  : 'Could not load weather history. Check your internet connection and Firebase settings, then try again.',
              textAlign: TextAlign.center,
            ),
          ),
        ),
        data: (entries) => _buildCalendar(context, entries),
      ),
    );
  }

  Widget _buildCalendar(
    BuildContext context,
    List<WeatherHistoryEntry> entries,
  ) {
    final archiveStatus = ref.watch(weatherHistoryArchiveStatusProvider);
    final readings = {for (final entry in entries) _dateKey(entry.date): entry};
    final forecasts = <String, Map<String, dynamic>>{
      for (final forecast in widget.dailyForecast)
        forecast['date'] as String: forecast,
    };
    final selectedReading = readings[_dateKey(_selectedDate)];
    final selectedForecast = forecasts[_dateKey(_selectedDate)];
    final firstWeekdayOffset =
        DateTime(_month.year, _month.month, 1).weekday - 1;
    final daysInMonth = DateTime(_month.year, _month.month + 1, 0).day;
    final cellCount = ((firstWeekdayOffset + daysInMonth + 6) ~/ 7) * 7;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            IconButton(
              tooltip: 'Previous month',
              onPressed: () => _moveMonth(-1),
              icon: const Icon(Icons.chevron_left),
            ),
            Text(
              DateFormat('MMMM yyyy').format(_month),
              style: Theme.of(context).textTheme.titleLarge,
            ),
            IconButton(
              tooltip: 'Next month',
              onPressed: () => _moveMonth(1),
              icon: const Icon(Icons.chevron_right),
            ),
          ],
        ),
        const SizedBox(height: 8),
        const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _CalendarLegend(color: Colors.blue, label: 'Saved'),
            SizedBox(width: 16),
            _CalendarLegend(color: Colors.orange, label: 'Forecast'),
          ],
        ),
        const SizedBox(height: 8),
        const Row(
          children: [
            _WeekdayLabel('Mon'),
            _WeekdayLabel('Tue'),
            _WeekdayLabel('Wed'),
            _WeekdayLabel('Thu'),
            _WeekdayLabel('Fri'),
            _WeekdayLabel('Sat'),
            _WeekdayLabel('Sun'),
          ],
        ),
        const SizedBox(height: 8),
        GridView.builder(
          itemCount: cellCount,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 7,
            childAspectRatio: 0.78,
          ),
          itemBuilder: (context, index) {
            final day = index - firstWeekdayOffset + 1;
            if (day < 1 || day > daysInMonth) return const SizedBox.shrink();

            final date = DateTime(_month.year, _month.month, day);
            final reading = readings[_dateKey(date)];
            final forecast = forecasts[_dateKey(date)];
            final selected = _dateKey(date) == _dateKey(_selectedDate);
            final colorScheme = Theme.of(context).colorScheme;

            return InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () => setState(() => _selectedDate = date),
              child: Container(
                margin: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  color: selected ? colorScheme.primaryContainer : null,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '$day',
                      style: TextStyle(
                        fontWeight: selected ? FontWeight.bold : null,
                      ),
                    ),
                    if (reading != null)
                      Text(
                        '${reading.temperatureC.round()}°',
                        style: TextStyle(
                          color: colorScheme.primary,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    if (reading == null && forecast != null)
                      Text(
                        '${(forecast['day'] as Map<String, dynamic>)['maxtemp_c'].round()}°',
                        style: TextStyle(
                          color: colorScheme.secondary,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                  ],
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 20),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: selectedReading != null
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        DateFormat('EEEE, MMMM d').format(selectedReading.date),
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${selectedReading.temperatureC.round()}°C · ${selectedReading.condition}',
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      const Text('Saved observation'),
                    ],
                  )
                : selectedForecast != null
                ? _forecastDetails(context, selectedForecast)
                : Text(
                    '${DateFormat('EEEE, MMMM d').format(_selectedDate)}\nNo saved temperature for this date.',
                  ),
          ),
        ),
        const SizedBox(height: 12),
        const Text(
          'Each saved day is one weather reading for this city.',
          textAlign: TextAlign.center,
        ),
        if (archiveStatus != null) ...[
          const SizedBox(height: 8),
          Text(
            archiveStatus,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
            textAlign: TextAlign.center,
          ),
        ],
      ],
    );
  }

  Widget _forecastDetails(BuildContext context, Map<String, dynamic> forecast) {
    final day = forecast['day'] as Map<String, dynamic>;
    final condition =
        (day['condition'] as Map<String, dynamic>)['text'] as String;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          DateFormat(
            'EEEE, MMMM d',
          ).format(DateTime.parse(forecast['date'] as String)),
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        Text(
          '$condition · ${day['maxtemp_c'].round()}° / ${day['mintemp_c'].round()}°C',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const Text('Weather forecast'),
      ],
    );
  }
}

class _CalendarLegend extends StatelessWidget {
  final Color color;
  final String label;

  const _CalendarLegend({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(label, style: Theme.of(context).textTheme.labelMedium),
      ],
    );
  }
}

class _WeekdayLabel extends StatelessWidget {
  final String label;

  const _WeekdayLabel(this.label);

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Center(
        child: Text(label, style: Theme.of(context).textTheme.labelSmall),
      ),
    );
  }
}
