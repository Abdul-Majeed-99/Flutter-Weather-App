const _weatherConditionAssets = {
  'clear',
  'sunny',
  'partlycloudy',
  'cloudy',
  'heavycloudy',
  'fog',
  'mist',
  'overcast',
  'lightdrizzle',
  'patchylightdrizzle',
  'lightrain',
  'lightrainshower',
  'moderaterain',
  'moderaterainattimes',
  'heavyrain',
  'moderateorheavyrainshower',
  'moderateorheavyrainwiththunder',
  'patchylightrain',
  'patchylightrainwiththunder',
  'patchyrainpossible',
  'thunderyoutbreakspossible',
};

const _weatherConditionAliases = {'patchyrainnearby': 'patchyrainpossible'};

String weatherConditionAssetName(String condition) {
  final normalized = condition.toLowerCase().replaceAll(
    RegExp(r'[^a-z0-9]'),
    '',
  );
  final assetName = _weatherConditionAliases[normalized] ?? normalized;
  final supportedAsset = _weatherConditionAssets.contains(assetName)
      ? assetName
      : 'cloudy';
  return '$supportedAsset.png';
}
