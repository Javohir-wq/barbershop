import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'app_state.dart';
import 'screens/splash_screen.dart';
import 'services/bookings_store.dart';
import 'services/comments_store.dart';
import 'services/content_repo.dart';
import 'services/firebase_config.dart';
import 'theme.dart';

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

  if (FirebaseConfig.isConfigured) {
    try {
      await Firebase.initializeApp(options: FirebaseConfig.options);
      ContentRepo.firebaseReady = true;
    } catch (e) {
      debugPrint('Firebase init failed: $e');
    }
  }

  await commentsStore.init();
  await bookingsStore.init();
  await contentRepo.init();

  runApp(
    EasyLocalization(
      supportedLocales: supportedLocales,
      path: 'assets/translations',
      fallbackLocale: const Locale('uz'),
      startLocale: Locale(appState.localeCode),
      useOnlyLangCode: true,
      saveLocale: false,
      useFallbackTranslations: true,
      child: const BarbershopApp(),
    ),
  );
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
          locale: appState.localeCode == 'uz'
              ? const Locale('en')
              : Locale(appState.localeCode),
          supportedLocales: context.supportedLocales,
          localizationsDelegates: context.localizationDelegates,
          home: const SplashScreen(),
        );
      },
    );
  }
}
