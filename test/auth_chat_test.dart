import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:barbershop/app_state.dart';
import 'package:barbershop/services/auth_service.dart';
import 'package:barbershop/services/chat_store.dart';

void main() {
  test('real accounts, phone login and saved chat messages', () async {
    SharedPreferences.setMockInitialValues({});
    await appState.load();
    final auth = AuthService();

    // Sign up two users with real phone numbers.
    expect(
      await auth.signUp('Ali', 'ali@test.uz', 'secret1',
          phone: '+998 90 111 22 33'),
      isNull,
    );
    expect(appState.loggedIn, isTrue);
    expect(appState.userName, 'Ali');
    expect(appState.userPhone, '+998901112233');
    expect(
      await auth.signUp('Vali', 'vali@test.uz', 'secret2',
          phone: '90 222 33 44'),
      isNull,
    );

    // Bad phone number and duplicate email are rejected.
    expect(
      await auth.signUp('X', 'x@test.uz', 'secret3', phone: '123'),
      'err_phone_invalid',
    );
    expect(
      await auth.signUp('Y', 'ali@test.uz', 'secret3', phone: '90 999 88 77'),
      'err_exists',
    );

    // Wrong password and unknown account are rejected.
    expect(await auth.signIn('ali@test.uz', 'wrong'), 'err_invalid');
    expect(await auth.signIn('nobody@test.uz', 'secret1'), 'err_invalid');

    // Login by phone number.
    expect(await auth.signIn('+998 90 111 22 33', 'secret1'), isNull);
    expect(appState.userEmail, 'ali@test.uz');

    // Name can be changed.
    await auth.updateName('Alisher');
    expect(appState.userName, 'Alisher');

    // Session stays saved: reload keeps the user logged in.
    await appState.load();
    expect(appState.loggedIn, isTrue);
    expect(appState.userName, 'Alisher');

    // Chat messages are saved and visible to both sides.
    await chatStore.init();
    await chatStore.send(
      me: 'ali@test.uz',
      peer: 'vali@test.uz',
      text: 'Salom',
    );
    expect(chatStore.messagesFor('vali@test.uz', 'ali@test.uz').length, 1);
    await chatStore.init();
    expect(
      chatStore.messagesFor('ali@test.uz', 'vali@test.uz').single.text,
      'Salom',
    );

    // Messages stay until the user deletes them.
    await chatStore.deleteChat('ali@test.uz', 'vali@test.uz');
    expect(chatStore.messagesFor('ali@test.uz', 'vali@test.uz'), isEmpty);
  });
}
