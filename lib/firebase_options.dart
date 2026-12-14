import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

class FirebaseOptionsConfig {
  static const _apiKey = String.fromEnvironment('FIREBASE_API_KEY');
  static const _appId = String.fromEnvironment('FIREBASE_APP_ID');
  static const _messagingSenderId = String.fromEnvironment(
    'FIREBASE_MESSAGING_SENDER_ID',
  );
  static const _projectId = String.fromEnvironment('FIREBASE_PROJECT_ID');
  static const _authDomain = String.fromEnvironment('FIREBASE_AUTH_DOMAIN');
  static const _storageBucket = String.fromEnvironment(
    'FIREBASE_STORAGE_BUCKET',
  );

  static bool _isConfiguredValue(String value) =>
      value.isNotEmpty && !value.startsWith('replace-with-');

  static FirebaseOptions? get current {
    final hasRequiredOptions =
        _isConfiguredValue(_apiKey) &&
        _isConfiguredValue(_appId) &&
        _isConfiguredValue(_messagingSenderId) &&
        _isConfiguredValue(_projectId) &&
        (!kIsWeb || _isConfiguredValue(_authDomain));
    if (!hasRequiredOptions) return null;

    return FirebaseOptions(
      apiKey: _apiKey,
      appId: _appId,
      messagingSenderId: _messagingSenderId,
      projectId: _projectId,
      authDomain: _authDomain.isEmpty ? null : _authDomain,
      storageBucket: _storageBucket.isEmpty ? null : _storageBucket,
    );
  }
}
