import 'package:budget_tracker/core/constants/default_categories.dart';
import 'package:budget_tracker/database/app_database.dart';
import 'package:budget_tracker/database/converters/transaction_type.dart';
import 'package:budget_tracker/database/database_provider.dart';
import 'package:budget_tracker/features/transactions/presentation/screens/add_edit_transaction_screen.dart';
import 'package:budget_tracker/routing/app_router.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// Runs the form inside the real router, the way the user reaches it.
void main() {
  late AppDatabase db;
  late ProviderContainer container;

  setUp(() async {
    db = AppDatabase.inMemory(seedDefaults: true);
    container = ProviderContainer(
      overrides: [databaseProvider.overrideWithValue(db)],
    );
    final now = DateTime.now().toUtc();
    await db.transactionDao.insertTransaction(
      TransactionsCompanion.insert(
        id: 'lunch',
        amount: 18000,
        type: TransactionType.expense,
        categoryId: DefaultCategories.foodId,
        source: 'Tunai',
        date: now,
        createdAt: now,
      ),
    );
  });

  tearDown(() async {
    container.dispose();
    await db.close();
  });

  Future<void> openPage(WidgetTester tester, String location) async {
    final router = container.read(appRouterProvider);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();
    router.push(location);
    await tester.pumpAndSettle();
  }

  Future<void> closeApp(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();
  }

  testWidgets('undo brings a deleted transaction back', (tester) async {
    await openPage(tester, '/transactions/edit/lunch');

    await tester.tap(find.byIcon(Icons.delete_outline));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Hapus'));
    await tester.pumpAndSettle();
    expect(find.byType(AddEditTransactionScreen), findsNothing);
    expect(await db.transactionDao.getTransactionById('lunch'), isNull);

    await tester.tap(find.text('Urungkan'));
    await tester.pumpAndSettle();

    expect(await db.transactionDao.getTransactionById('lunch'), isNotNull);
    await closeApp(tester);
  });

  testWidgets('income never gets an expense category suggestion',
      (tester) async {
    await openPage(tester, '/transactions/add');
    await tester.enterText(find.byType(TextFormField).last, 'Jual kopi');
    await tester.pumpAndSettle();
    const chip = ValueKey('category_suggestion_chip');
    expect(find.byKey(chip), findsOneWidget);

    await tester.ensureVisible(find.byIcon(Icons.arrow_upward));
    await tester.tap(find.byIcon(Icons.arrow_upward));
    await tester.pumpAndSettle();

    expect(find.byKey(chip), findsNothing);
    await closeApp(tester);
  });
}
