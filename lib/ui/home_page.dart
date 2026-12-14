import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_weather_app_v2/components/hourly_forecast_card.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_weather_app_v2/components/weather_item.dart';
import 'package:flutter_weather_app_v2/constants.dart';
import 'package:flutter_weather_app_v2/models/weather_snapshot.dart';
import 'package:flutter_weather_app_v2/providers/saved_city_provider.dart';
import 'package:flutter_weather_app_v2/providers/weather_provider.dart';
import 'package:flutter_weather_app_v2/services/location_service.dart';
import 'package:flutter_weather_app_v2/services/weather_repository.dart';
import 'package:flutter_weather_app_v2/ui/detail_page.dart';
import 'package:flutter_weather_app_v2/ui/saved_cities_page.dart';
import 'package:flutter_weather_app_v2/ui/weather_calendar_page.dart';
import 'package:flutter_weather_app_v2/weather_condition_asset.dart';
import 'package:intl/intl.dart';
import 'package:sqflite/sqflite.dart';

class _CitySearchSheet extends ConsumerStatefulWidget {
  final TextEditingController controller;
  final ValueChanged<String> onSelected;

  const _CitySearchSheet({required this.controller, required this.onSelected});

  @override
  ConsumerState<_CitySearchSheet> createState() => _CitySearchSheetState();
}

class _CitySearchSheetState extends ConsumerState<_CitySearchSheet> {
  List<Map<String, dynamic>> _suggestions = const [];
  bool _loading = false;
  String _error = '';

  Future<void> _search(String query) async {
    if (query.trim().length < 2) {
      setState(() {
        _suggestions = const [];
        _loading = false;
        _error = '';
      });
      return;
    }

    setState(() {
      _loading = true;
      _error = '';
    });

    try {
      final suggestions = await ref
          .read(weatherRepositoryProvider)
          .searchCities(query);
      if (!mounted) return;
      setState(() {
        _suggestions = suggestions;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _suggestions = const [];
        _loading = false;
        _error = 'Unable to find cities.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final constants = Constants();
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 10,
          bottom: MediaQuery.viewInsetsOf(context).bottom + 12,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 70,
              child: Divider(thickness: 3.5, color: constants.primaryColor),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: widget.controller,
              autofocus: true,
              textInputAction: TextInputAction.search,
              onChanged: _search,
              onSubmitted: widget.onSelected,
              decoration: InputDecoration(
                prefixIcon: Icon(Icons.search, color: constants.primaryColor),
                suffixIcon: widget.controller.text.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Clear',
                        onPressed: () {
                          widget.controller.clear();
                          _search('');
                        },
                        icon: Icon(Icons.close, color: constants.primaryColor),
                      ),
                hintText: 'Search city, for example Islamabad',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 8),
            if (_loading)
              const Padding(
                padding: EdgeInsets.all(16),
                child: CircularProgressIndicator(),
              )
            else if (_error.isNotEmpty)
              Padding(padding: const EdgeInsets.all(12), child: Text(_error))
            else if (widget.controller.text.trim().length >= 2 &&
                _suggestions.isEmpty)
              const Padding(
                padding: EdgeInsets.all(12),
                child: Text('No matching cities found.'),
              )
            else
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 280),
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: _suggestions.length,
                  separatorBuilder: (context, index) =>
                      const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final city = _suggestions[index];
                    final name = city['name'] as String;
                    final region = city['region'] as String? ?? '';
                    final country = city['country'] as String? ?? '';
                    final subtitle = [
                      if (region.isNotEmpty) region,
                      if (country.isNotEmpty) country,
                    ].join(', ');
                    return ListTile(
                      leading: const Icon(Icons.location_on_outlined),
                      title: Text(name),
                      subtitle: subtitle.isEmpty ? null : Text(subtitle),
                      onTap: () => widget.onSelected(name),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  final TextEditingController _cityController = TextEditingController();
  final Constants _constants = Constants();

  void _submitSearch(BuildContext context, String searchText) {
    if (searchText.trim().isEmpty) return;
    ref.read(weatherProvider.notifier).searchCity(searchText);
    Navigator.of(context).pop();
  }

  Future<void> _saveCurrentCity(BuildContext context, String city) async {
    try {
      final added = await ref.read(savedCityRepositoryProvider).addCity(city);
      ref.invalidate(savedCitiesProvider);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(added ? '$city saved.' : '$city is already saved.'),
        ),
      );
    } on UnsupportedError {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Saving cities requires an Android or iOS device.'),
        ),
      );
    } on DatabaseException {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to save this city.')),
      );
    }
  }

  @override
  void dispose() {
    _cityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final weatherState = ref.watch(weatherProvider);
    return weatherState.when(
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (error, stackTrace) {
        final message = error is WeatherApiKeyMissingException
            ? 'Configure WEATHER_API_KEY to load weather.'
            : error is LocationAccessException
            ? error.message
            : 'Unable to load weather. Check your connection, city, and API key.';
        return Scaffold(
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(message, textAlign: TextAlign.center),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: () => ref.read(weatherProvider.notifier).retry(),
                    child: const Text('Try again'),
                  ),
                ],
              ),
            ),
          ),
        );
      },
      data: (weather) => _buildWeatherPage(context, weather),
    );
  }

  Widget _buildWeatherPage(BuildContext context, WeatherSnapshot weather) {
    if (!kIsWeb) {
      SystemChrome.setEnabledSystemUIMode(
        SystemUiMode.manual,
        overlays: SystemUiOverlay.values,
      );
    }

    Size size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: Colors.white,
      resizeToAvoidBottomInset: false,
      drawer: Drawer(
        child: SafeArea(
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              const DrawerHeader(
                child: Align(
                  alignment: Alignment.bottomLeft,
                  child: Text(
                    'Weather',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              ListTile(
                leading: const Icon(Icons.favorite_border),
                title: const Text('Save current city'),
                onTap: () {
                  Navigator.of(context).pop();
                  _saveCurrentCity(context, weather.locationName);
                },
              ),
              ListTile(
                leading: const Icon(Icons.my_location),
                title: const Text('Use current location'),
                onTap: () {
                  Navigator.of(context).pop();
                  ref.read(weatherProvider.notifier).useCurrentLocation();
                },
              ),
              ListTile(
                leading: const Icon(Icons.list_alt),
                title: const Text('Saved cities'),
                onTap: () {
                  Navigator.of(context).pop();
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const SavedCitiesPage(),
                    ),
                  );
                },
              ),
              ListTile(
                leading: const Icon(Icons.calendar_month),
                title: const Text('Weather history'),
                onTap: () {
                  Navigator.of(context).pop();
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => WeatherCalendarPage(
                        city: weather.locationName,
                        dailyForecast: weather.dailyForecast,
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
      body: Container(
        width: size.width,
        height: size.height,
        padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
        color: _constants.primaryColor.withValues(alpha: .1),
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                flex: 7,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    vertical: 10,
                    horizontal: 10,
                  ),
                  decoration: BoxDecoration(
                    gradient: _constants.linearGradientBlue,
                    boxShadow: [
                      BoxShadow(
                        color: _constants.primaryColor.withValues(alpha: .5),
                        spreadRadius: 5,
                        blurRadius: 7,
                        offset: const Offset(0, 3),
                      ),
                    ],
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    //crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          if (size.width >= 320)
                            Builder(
                              builder: (scaffoldContext) => IconButton(
                                tooltip: 'Open menu',
                                onPressed: () =>
                                    Scaffold.of(scaffoldContext).openDrawer(),
                                icon: Image.asset(
                                  'assets/menu.png',
                                  width: 40,
                                  height: 40,
                                ),
                              ),
                            ),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Image.asset("assets/pin.png", width: 20),
                              const SizedBox(width: 2),
                              Text(
                                weather.locationName,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 16.0,
                                ),
                              ),
                              IconButton(
                                onPressed: () {
                                  _cityController.clear();
                                  showModalBottomSheet<void>(
                                    context: context,
                                    isScrollControlled: true,
                                    useSafeArea: true,
                                    builder: (_) => _CitySearchSheet(
                                      controller: _cityController,
                                      onSelected: (searchText) =>
                                          _submitSearch(context, searchText),
                                    ),
                                  );
                                },
                                icon: const Icon(
                                  Icons.keyboard_arrow_down,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                          if (size.width >= 320)
                            IconButton(
                              tooltip: 'Weather history',
                              onPressed: () => Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => WeatherCalendarPage(
                                    city: weather.locationName,
                                    dailyForecast: weather.dailyForecast,
                                  ),
                                ),
                              ),
                              icon: const Icon(
                                Icons.calendar_month,
                                color: Colors.white,
                                size: 32,
                              ),
                            ),
                        ],
                      ),
                      SizedBox(
                        height: 160,
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 350),
                          child: Image.asset(
                            'assets/${weatherConditionAssetName(weather.condition)}',
                            key: ValueKey(weather.condition),
                          ),
                        ),
                      ),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(top: 8.0),
                            child: AnimatedSwitcher(
                              duration: const Duration(milliseconds: 250),
                              child: Text(
                                weather.temperatureC.round().toString(),
                                key: ValueKey(
                                  '${weather.locationName}-${weather.temperatureC}',
                                ),
                                style: TextStyle(
                                  fontSize: 80,
                                  fontWeight: FontWeight.bold,
                                  foreground: Paint()
                                    ..shader = _constants.shader,
                                ),
                              ),
                            ),
                          ),
                          Text(
                            'o',
                            style: TextStyle(
                              fontSize: 40,
                              fontWeight: FontWeight.bold,
                              foreground: Paint()..shader = _constants.shader,
                            ),
                          ),
                        ],
                      ),
                      Text(
                        weather.condition,
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 20.0,
                        ),
                      ),
                      Text(
                        DateFormat('MMMMEEEEd').format(weather.localTime),
                        style: const TextStyle(color: Colors.white70),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: const Divider(color: Colors.white70),
                      ),
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: size.width < 500 ? 8 : 40,
                        ),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              WeatherItem(
                                value: weather.windSpeedKph.round(),
                                unit: 'km/h',
                                imageUrl: 'assets/windspeed.png',
                              ),
                              WeatherItem(
                                value: weather.humidity.round(),
                                unit: '%',
                                imageUrl: 'assets/humidity.png',
                              ),
                              WeatherItem(
                                value: weather.cloud.round(),
                                unit: '%',
                                imageUrl: 'assets/cloud.png',
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                flex: 2,
                child: Container(
                  padding: const EdgeInsets.only(top: 4),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Today',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 20.0,
                            ),
                          ),
                          GestureDetector(
                            onTap: weather.dailyForecast.isEmpty
                                ? null
                                : () => Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => DetailPage(
                                        dailyForecastWeather:
                                            weather.dailyForecast,
                                      ),
                                    ),
                                  ),
                            child: Text(
                              'Forecasts',
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 16,
                                color: weather.dailyForecast.isEmpty
                                    ? _constants.greyColor
                                    : _constants.primaryColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        height: 110,
                        child: ListView.builder(
                          itemCount: weather.hourlyForecast.length,
                          scrollDirection: Axis.horizontal,
                          physics: const BouncingScrollPhysics(),
                          itemBuilder: (BuildContext context, int index) {
                            final forecast = weather.hourlyForecast[index];
                            final forecastTime = DateTime.parse(
                              forecast['time'] as String,
                            );
                            final condition =
                                (forecast['condition']
                                        as Map<String, dynamic>)['text']
                                    as String;
                            final now = weather.localTime;

                            return HourlyForecastCard(
                              forecastTime: forecastTime,
                              condition: condition,
                              iconAsset:
                                  'assets/${weatherConditionAssetName(condition)}',
                              temperatureC: forecast['temp_c'] as num,
                              windSpeedKph: forecast['wind_kph'] as num,
                              humidity: (forecast['humidity'] as num).round(),
                              chanceOfRain: (forecast['chance_of_rain'] as num)
                                  .round(),
                              isCurrentHour:
                                  now.year == forecastTime.year &&
                                  now.month == forecastTime.month &&
                                  now.day == forecastTime.day &&
                                  now.hour == forecastTime.hour,
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
