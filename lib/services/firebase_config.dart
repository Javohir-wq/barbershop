import 'package:firebase_core/firebase_core.dart';

/// Firebase settings.
/// Defaults match `android/app/google-services.json` (project barbershop-20de7).
/// You can override them with `--dart-define` values (see README).
class FirebaseConfig {
  static const apiKey = String.fromEnvironment(
    'FIREBASE_API_KEY',
    defaultValue: 'AIzaSyD8dwz_wBtxCYExxqnMTZjGKigp9Ep0F3U',
  );
  static const appId = String.fromEnvironment(
    'FIREBASE_APP_ID',
    defaultValue: '1:982517608299:android:7063bd60803f5e5953662e',
  );
  static const messagingSenderId = String.fromEnvironment(
    'FIREBASE_MESSAGING_SENDER_ID',
    defaultValue: '982517608299',
  );
  static const projectId = String.fromEnvironment(
    'FIREBASE_PROJECT_ID',
    defaultValue: 'barbershop-20de7',
  );
  static const storageBucket = String.fromEnvironment(
    'FIREBASE_STORAGE_BUCKET',
    defaultValue: 'barbershop-20de7.firebasestorage.app',
  );
  static const authDomain = String.fromEnvironment('FIREBASE_AUTH_DOMAIN');

  static bool get isConfigured => apiKey.isNotEmpty && projectId.isNotEmpty;

  static FirebaseOptions get options => FirebaseOptions(
        apiKey: apiKey,
        appId: appId,
        messagingSenderId: messagingSenderId,
        projectId: projectId,
        storageBucket: storageBucket,
        authDomain: authDomain.isEmpty ? null : authDomain,
      );
}
