import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:reading_tracker/features/catalogue/catalogue_model.dart';
import 'package:reading_tracker/features/catalogue/catalogue_screen.dart';
import 'package:reading_tracker/features/catalogue/fake_catalogue_repository.dart';

void main() {
  testWidgets('no connection and no cache → the offline view with Retry', (
    tester,
  ) async {
    final model = CatalogueModel(FakeCatalogueRepository(fail: true));
    await model.load();

    await tester.pumpWidget(
      MaterialApp(
        home: ChangeNotifierProvider.value(
          value: model,
          child: const CatalogueScreen(),
        ),
      ),
    );

    expect(find.text('No connection'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
  });
}
