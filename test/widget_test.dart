import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:barbershop/app_state.dart';
import 'package:barbershop/main.dart';

void main() {
  testWidgets('Barbershop app shows splash screen', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    await appState.load();

    await tester.pumpWidget(const BarbershopApp());
    await tester.pump();
    await tester.pump();

    expect(find.text('Yuklanmoqda...'), findsOneWidget);
    expect(find.text('Look Better. Feel Better.'), findsOneWidget);

    // Let the splash timer finish so no timer stays pending.
    await tester.pump(const Duration(seconds: 3));
    await tester.pump();
  });

  testWidgets('Language switches between uz, ru and en', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    await appState.load();
    appState.setLocaleCode('uz');

    await tester.pumpWidget(const BarbershopApp());
    await tester.pump();
    await tester.pump();
    expect(find.text('Yuklanmoqda...'), findsOneWidget);

    appState.setLocaleCode('ru');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.text('Загрузка...'), findsOneWidget);

    appState.setLocaleCode('en');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.text('Loading...'), findsOneWidget);

    appState.setLocaleCode('uz');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.text('Yuklanmoqda...'), findsOneWidget);

    // Let the splash timer finish so no timer stays pending.
    await tester.pump(const Duration(seconds: 3));
    await tester.pump();
  });
}
