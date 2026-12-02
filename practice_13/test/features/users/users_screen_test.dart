import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:users_api/features/users/users_model.dart';
import 'package:users_api/features/users/users_screen.dart';

import '../../fakes/fake_user_repository.dart';

void main() {
  testWidgets('shows the offline view and Retry', (tester) async {
    // Arrange: a model whose repository has no network.
    final repo = FakeUserRepository(fail: true);
    final model = UsersModel(repo);
    await model.load();

    await tester.pumpWidget(
      MaterialApp(
        home: ChangeNotifierProvider.value(
          value: model,
          child: const UsersScreen(),
        ),
      ),
    );

    // Assert: the offline view.
    expect(find.text('No connection'), findsOneWidget);

    // Act: Retry. The fake now takes a second, so we can see the spinner.
    repo.delay = const Duration(seconds: 1);
    await tester.tap(find.text('Retry'));
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    // Let the retry finish: still no network → offline view again.
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('No connection'), findsOneWidget);
  });
}
