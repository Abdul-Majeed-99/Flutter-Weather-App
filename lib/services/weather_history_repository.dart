import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_weather_app_v2/models/weather_history_entry.dart';
import 'package:flutter_weather_app_v2/models/weather_snapshot.dart';
import 'package:intl/intl.dart';

class WeatherHistoryNotConfiguredException implements Exception {
  const WeatherHistoryNotConfiguredException();
}

class WeatherHistoryAuthenticationException implements Exception {
  const WeatherHistoryAuthenticationException();
}

class WeatherHistoryRepository {
  const WeatherHistoryRepository();

  bool get isConfigured => Firebase.apps.isNotEmpty;

  Future<CollectionReference<Map<String, dynamic>>> _daysFor(
    String city,
  ) async {
    if (Firebase.apps.isEmpty) {
      throw const WeatherHistoryNotConfiguredException();
    }
    var user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      try {
        user = (await FirebaseAuth.instance.signInAnonymously()).user;
      } on FirebaseAuthException {
        throw const WeatherHistoryAuthenticationException();
      }
    }
    if (user == null) {
      throw const WeatherHistoryAuthenticationException();
    }
    final cityId = base64Url.encode(utf8.encode(city.toLowerCase()));
    return FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('weather_history')
        .doc(cityId)
        .collection('days');
  }

  Future<void> saveSnapshot(WeatherSnapshot weather) async {
    final date = DateFormat('yyyy-MM-dd').format(weather.localTime);
    await (await _daysFor(weather.locationName)).doc(date).set({
      'city': weather.locationName,
      'date': date,
      'temperatureC': weather.temperatureC,
      'condition': weather.condition,
      'savedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<List<WeatherHistoryEntry>> getMonth({
    required String city,
    required DateTime month,
  }) async {
    final firstDay = DateTime(month.year, month.month, 1);
    final lastDay = DateTime(month.year, month.month + 1, 0);
    final query = await (await _daysFor(city))
        .where(
          'date',
          isGreaterThanOrEqualTo: DateFormat('yyyy-MM-dd').format(firstDay),
        )
        .where(
          'date',
          isLessThanOrEqualTo: DateFormat('yyyy-MM-dd').format(lastDay),
        )
        .orderBy('date')
        .get();
    return query.docs
        .map((document) => WeatherHistoryEntry.fromMap(document.data()))
        .toList(growable: false);
  }
}
