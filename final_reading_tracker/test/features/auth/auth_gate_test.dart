import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:reading_tracker/features/auth/auth_gate.dart';
import 'package:reading_tracker/features/auth/auth_model.dart';
import 'package:reading_tracker/features/auth/login_screen.dart';

import '../../fakes/fake_secure_store.dart';

void main() {
  testWidgets('token → home; sign out → login and the token is gone; '
      'sign in → home with a token', (tester) async {
    final store = FakeSecureStore('tok_1');
    final auth = AuthModel(store, token: 'tok_1');

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: auth,
        child: const MaterialApp(home: AuthGate(home: Text('HOME'))),
      ),
    );
    expect(find.text('HOME'), findsOneWidget);

    await auth.logout();
    await tester.pump();
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(store.token, isNull);

    // The fake login answers after one second.
    final login = auth.login('gulnaz@kbtu.kz', 'password1');
    await tester.pump(const Duration(seconds: 1));
    await login;
    await tester.pump();
    expect(find.text('HOME'), findsOneWidget);
    expect(store.token, isNotNull);
  });
}
