import 'package:bookie/features/catalogue/catalogue_model.dart';
import 'package:bookie/features/catalogue/catalogue_screen.dart';
import 'package:bookie/features/catalogue/fake_catalogue_repository.dart';
import 'package:bookie/features/shelf/fake_shelf_repository.dart';
import 'package:bookie/features/shelf/shelf_model.dart';
import 'package:bookie/features/shelf/shelf_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('Catalogue error and retry', (tester) async {
    final repo = FakeCatalogueRepository(shouldFail: true);
    final model = CatalogueModel(repo);
    final shelf = ShelfModel(FakeShelfRepository());
    await model.load();
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: model),
          ChangeNotifierProvider.value(value: shelf),
        ],
        child: const MaterialApp(home: CatalogueScreen()),
      ),
    );
    expect(find.text('Retry'), findsOneWidget);
    repo.shouldFail = false;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.text('Pride and Prejudice'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    model.dispose();
    shelf.dispose();
  });
  testWidgets('Shelf error and retry', (tester) async {
    final repo = FakeShelfRepository(shouldFail: true);
    final model = ShelfModel(repo);
    await model.load();
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: model,
        child: const MaterialApp(home: ShelfScreen()),
      ),
    );
    expect(find.text('Retry'), findsOneWidget);
    repo.shouldFail = false;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(
      find.text('Your shelf is waiting for its first book.'),
      findsOneWidget,
    );
    await tester.pumpWidget(const SizedBox());
    model.dispose();
  });
}
