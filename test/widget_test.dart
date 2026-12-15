import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:barbershop/app_state.dart';
import 'package:barbershop/main.dart';

void main() {
  testWidgets('Barbershop app shows splash screen', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    await appState.load();

    await tester.pumpWidget(
      EasyLocalization(
        supportedLocales: supportedLocales,
        path: 'assets/translations',
        fallbackLocale: const Locale('uz'),
        startLocale: const Locale('uz'),
        useOnlyLangCode: true,
        saveLocale: false,
        child: const BarbershopApp(),
      ),
    );
    await tester.pump();
    await tester.pump();

    expect(find.text('Yuklanmoqda...'), findsOneWidget);
    expect(find.text('Look Better. Feel Better.'), findsOneWidget);

    // Let the splash timer finish so no timer stays pending.
    await tester.pump(const Duration(seconds: 3));
    await tester.pump();
  });
}
