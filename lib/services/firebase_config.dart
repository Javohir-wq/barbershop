import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

/// Firebase settings for project barbershop-20de7.
/// Defaults match `android/app/google-services.json` (Android) and the
/// Firebase Web app config. You can override them with `--dart-define`.
class FirebaseConfig {
  static const _apiKey = String.fromEnvironment(
    'FIREBASE_API_KEY',
    defaultValue: 'AIzaSyD8dwz_wBtxCYExxqnMTZjGKigp9Ep0F3U',
  );
  static const _appId = String.fromEnvironment(
    'FIREBASE_APP_ID',
    defaultValue: '1:982517608299:android:7063bd60803f5e5953662e',
  );
  static const _messagingSenderId = String.fromEnvironment(
    'FIREBASE_MESSAGING_SENDER_ID',
    defaultValue: '982517608299',
  );
  static const _projectId = String.fromEnvironment(
    'FIREBASE_PROJECT_ID',
    defaultValue: 'barbershop-20de7',
  );
  static const _storageBucket = String.fromEnvironment(
    'FIREBASE_STORAGE_BUCKET',
    defaultValue: 'barbershop-20de7.firebasestorage.app',
  );
  static const authDomain = String.fromEnvironment('FIREBASE_AUTH_DOMAIN');

  // Web app config.
  static const _webApiKey = String.fromEnvironment(
    'FIREBASE_WEB_API_KEY',
    defaultValue: 'AIzaSyAU-IoSIFFppL4QTe2kEnIeflHugunqklY',
  );
  static const _webAppId = String.fromEnvironment(
    'FIREBASE_WEB_APP_ID',
    defaultValue: '1:982517608299:web:789bdf68057d9ac753662e',
  );
  static const _webAuthDomain = String.fromEnvironment(
    'FIREBASE_WEB_AUTH_DOMAIN',
    defaultValue: 'barbershop-20de7.firebaseapp.com',
  );
  static const _measurementId = String.fromEnvironment(
    'FIREBASE_MEASUREMENT_ID',
    defaultValue: 'G-SL5ZQW6GHP',
  );

  static bool get isConfigured =>
      (kIsWeb ? _webApiKey : _apiKey).isNotEmpty && _projectId.isNotEmpty;

  static FirebaseOptions get options => kIsWeb
      ? FirebaseOptions(
          apiKey: _webApiKey,
          appId: _webAppId,
          messagingSenderId: _messagingSenderId,
          projectId: _projectId,
          storageBucket: _storageBucket,
          authDomain: _webAuthDomain,
          measurementId: _measurementId,
        )
      : FirebaseOptions(
          apiKey: _apiKey,
          appId: _appId,
          messagingSenderId: _messagingSenderId,
          projectId: _projectId,
          storageBucket: _storageBucket,
          authDomain: authDomain.isEmpty ? null : authDomain,
        );
}
