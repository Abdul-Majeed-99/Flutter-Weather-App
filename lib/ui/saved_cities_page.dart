import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_weather_app_v2/providers/saved_city_provider.dart';
import 'package:flutter_weather_app_v2/providers/weather_provider.dart';
import 'package:material_ui/material_ui.dart';

class SavedCitiesPage extends ConsumerWidget {
  const SavedCitiesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final savedCities = ref.watch(savedCitiesProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Saved cities')),
      body: savedCities.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              error is UnsupportedError
                  ? 'Saved cities are available on Android or iOS.'
                  : 'Unable to load saved cities.',
              textAlign: TextAlign.center,
            ),
          ),
        ),
        data: (cities) {
          if (cities.isEmpty) {
            return const Center(
              child: Text(
                'No saved cities yet. Save a city from the home screen.',
              ),
            );
          }

          return ListView.builder(
            itemCount: cities.length,
            itemBuilder: (context, index) {
              final city = cities[index];
              return ListTile(
                leading: const Icon(Icons.location_city),
                title: Text(city.name),
                onTap: () {
                  ref.read(weatherProvider.notifier).searchCity(city.name);
                  Navigator.of(context).pop();
                },
                trailing: IconButton(
                  tooltip: 'Remove ${city.name}',
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () async {
                    await ref
                        .read(savedCityRepositoryProvider)
                        .removeCity(city.id);
                    ref.invalidate(savedCitiesProvider);
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}
