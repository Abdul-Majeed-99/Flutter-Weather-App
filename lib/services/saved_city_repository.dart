import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as path;
import 'package:sqflite/sqflite.dart';

import 'package:flutter_weather_app_v2/models/saved_city.dart';

class SavedCityRepository {
  Database? _database;

  Future<Database> get _db async {
    if (kIsWeb ||
        (defaultTargetPlatform != TargetPlatform.android &&
            defaultTargetPlatform != TargetPlatform.iOS)) {
      throw UnsupportedError('Saved cities require an Android or iOS device.');
    }

    final existing = _database;
    if (existing != null) return existing;

    final databasePath = await getDatabasesPath();
    final database = await openDatabase(
      path.join(databasePath, 'weather_app.db'),
      version: 1,
      onCreate: (db, version) async {
        await db.execute(
          'CREATE TABLE saved_cities (id INTEGER PRIMARY KEY AUTOINCREMENT, name TEXT NOT NULL UNIQUE)',
        );
      },
    );
    _database = database;
    return database;
  }

  Future<List<SavedCity>> getSavedCities() async {
    final rows = await (await _db).query('saved_cities', orderBy: 'name');
    return rows.map(SavedCity.fromMap).toList(growable: false);
  }

  Future<bool> addCity(String name) async {
    final result = await (await _db).insert('saved_cities', {
      'name': name.trim(),
    }, conflictAlgorithm: ConflictAlgorithm.ignore);
    return result != 0;
  }

  Future<void> removeCity(int id) async {
    await (await _db).delete('saved_cities', where: 'id = ?', whereArgs: [id]);
  }
}
