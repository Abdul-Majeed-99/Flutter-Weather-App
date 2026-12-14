class SavedCity {
  final int id;
  final String name;

  const SavedCity({required this.id, required this.name});

  factory SavedCity.fromMap(Map<String, Object?> map) {
    return SavedCity(id: map['id'] as int, name: map['name'] as String);
  }
}
