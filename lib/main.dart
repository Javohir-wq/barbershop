import 'dart:convert';

// Translations and Localization are only exposed from the package src folder.
// ignore: implementation_imports
import 'package:easy_localization/src/localization.dart';
// ignore: implementation_imports
import 'package:easy_localization/src/translations.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';

import 'app_state.dart';
import 'screens/splash_screen.dart';
import 'services/auth_service.dart';
import 'services/bookings_store.dart';
import 'services/comments_store.dart';
import 'services/contact_store.dart';
import 'services/notification_service.dart';
import 'services/notification_store.dart';
import 'services/schedule_store.dart';
import 'services/content_repo.dart';
import 'services/firebase_config.dart';
import 'theme.dart';
import 'widgets/app_background.dart';

const List<Locale> supportedLocales = [
  Locale('uz'),
  Locale('ru'),
  Locale('en'),
];

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      statusBarBrightness: Brightness.dark,
    ),
  );

  await appState.load();

  // Offline mode: only the configured admin account may keep admin rights.
  // Regular users stay logged in.
  if (appState.isAdmin && appState.userEmail != AuthService.adminEmail) {
    appState.clearAdminRights();
  }
  if (appState.loggedIn && appState.userEmail.isEmpty) {
    appState.signOut();
  }

  if (FirebaseConfig.isConfigured) {
    try {
      await Firebase.initializeApp(options: FirebaseConfig.options);
      ContentRepo.firebaseReady = true;
    } catch (e) {
      debugPrint('Firebase init failed: $e');
    }
  }

  await notificationService.init();
  await notificationStore.init();
  await commentsStore.init();
  await bookingsStore.init();
  await contactStore.init();
  await scheduleStore.init();
  await contentRepo.init();

  runApp(const BarbershopApp());
}

class BarbershopApp extends StatelessWidget {
  const BarbershopApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        return MaterialApp(
          title: 'Barbershop',
          debugShowCheckedModeBanner: false,
          theme: buildAppTheme(Brightness.light),
          darkTheme: buildAppTheme(Brightness.dark),
          themeMode: appState.themeMode,
          locale: Locale(appState.localeCode),
          supportedLocales: supportedLocales,
          localizationsDelegates: const [
            _AppLocalizationsDelegate(),
            _UzMaterialLocalizationsDelegate(),
            _UzCupertinoLocalizationsDelegate(),
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          builder: (context, child) => AppBackground(
            child: child ?? const SizedBox.shrink(),
          ),
          home: const SplashScreen(),
        );
      },
    );
  }
}

final Map<String, Translations> _translationsCache = {};

Future<Translations> _translationsFor(String code) async {
  final cached = _translationsCache[code];
  if (cached != null) return cached;
  final raw = await rootBundle.loadString('assets/translations/$code.json');
  final data = Map<String, dynamic>.from(jsonDecode(raw) as Map);
  final result = Translations(data);
  _translationsCache[code] = result;
  return result;
}

/// Loads the JSON translation file for the selected MaterialApp locale.
/// The MaterialApp locale is the single source of truth, so switching the
/// language always reloads the texts.
class _AppLocalizationsDelegate extends LocalizationsDelegate<Localization> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => supportedLocales
      .any((l) => l.languageCode == locale.languageCode);

  @override
  Future<Localization> load(Locale locale) async {
    final code = supportedLocales
        .firstWhere(
          (l) => l.languageCode == locale.languageCode,
          orElse: () => const Locale('uz'),
        )
        .languageCode;
    final translations = await _translationsFor(code);
    final fallback = await _translationsFor('uz');
    Localization.load(
      Locale(code),
      translations: translations,
      fallbackTranslations: fallback,
      useFallbackTranslationsForEmptyResources: true,
    );
    return Localization.instance;
  }

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

class _UzMaterialLocalizationsDelegate
    extends LocalizationsDelegate<MaterialLocalizations> {
  const _UzMaterialLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => locale.languageCode == 'uz';

  @override
  Future<MaterialLocalizations> load(Locale locale) =>
      GlobalMaterialLocalizations.delegate.load(const Locale('en'));

  @override
  bool shouldReload(
          covariant LocalizationsDelegate<MaterialLocalizations> old) =>
      false;
}

class _UzCupertinoLocalizationsDelegate
    extends LocalizationsDelegate<CupertinoLocalizations> {
  const _UzCupertinoLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => locale.languageCode == 'uz';

  @override
  Future<CupertinoLocalizations> load(Locale locale) =>
      GlobalCupertinoLocalizations.delegate.load(const Locale('en'));

  @override
  bool shouldReload(
          covariant LocalizationsDelegate<CupertinoLocalizations> old) =>
      false;
}
