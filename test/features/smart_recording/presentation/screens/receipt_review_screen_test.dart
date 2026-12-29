import 'package:budget_tracker/core/constants/default_categories.dart';
import 'package:budget_tracker/database/app_database.dart';
import 'package:budget_tracker/database/converters/transaction_type.dart';
import 'package:budget_tracker/database/database_provider.dart';
import 'package:budget_tracker/features/categories/providers/categories_provider.dart';
import 'package:budget_tracker/features/smart_recording/models/parsed_receipt.dart';
import 'package:budget_tracker/features/smart_recording/presentation/screens/receipt_review_screen.dart';
import 'package:budget_tracker/routing/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

void main() {
  late AppDatabase db;

  final foodCategory = Category(
    id: DefaultCategories.foodId,
    name: 'Food',
    icon: 'restaurant',
    color: 0xFF43A047,
    type: TransactionType.expense,
    isDefault: true,
    isActive: true,
    sortOrder: 0,
    createdAt: DateTime.utc(2026, 10, 1),
  );

  final shoppingCategory = Category(
    id: DefaultCategories.shoppingId,
    name: 'Shopping',
    icon: 'shopping_bag',
    color: 0xFFFB8C00,
    type: TransactionType.expense,
    isDefault: true,
    isActive: true,
    sortOrder: 1,
    createdAt: DateTime.utc(2026, 10, 1),
  );

  final sampleReceipt = ParsedReceipt(
    amount: 45000,
    merchant: 'INDOMARET',
    date: DateTime.utc(2026, 10, 30, 14, 30),
    suggestedCategoryId: DefaultCategories.shoppingId,
    suggestedCategoryName: DefaultCategories.shoppingName,
    rawText: 'INDOMARET\nTOTAL BELANJA: Rp 45.000\n30/10/2026',
    imagePath: '/mock/receipt.jpg',
    lines: const [
      'INDOMARET',
      'TOTAL BELANJA: Rp 45.000',
      '30/10/2026',
    ],
  );

  setUp(() async {
    db = AppDatabase.inMemory(seedDefaults: true);
  });

  tearDown(() async {
    await db.close();
  });

  Widget buildTestWidget({ParsedReceipt? receipt}) {
    final router = GoRouter(
      initialLocation: AppRoute.receiptReview.path,
      routes: [
        GoRoute(
          path: AppRoute.receiptReview.path,
          builder: (context, state) => ReceiptReviewScreen(
            initialReceipt: receipt,
          ),
        ),
        GoRoute(
          path: AppRoute.receiptPicker.path,
          builder: (context, state) => const Scaffold(
            body: Text('Receipt Picker Screen Target'),
          ),
        ),
        GoRoute(
          path: AppRoute.addTransaction.path,
          builder: (context, state) => const Scaffold(
            body: Text('Add Transaction Screen Target'),
          ),
        ),
      ],
    );

    return ProviderScope(
      overrides: [
        databaseProvider.overrideWithValue(db),
        activeCategoriesProvider.overrideWith(
          (ref) => Stream.value([foodCategory, shoppingCategory]),
        ),
        activeCategoriesByTypeProvider.overrideWith(
          (ref, type) => Stream.value(
            [foodCategory, shoppingCategory]
                .where((c) => c.type == type)
                .toList(),
          ),
        ),
      ],
      child: MaterialApp.router(
        routerConfig: router,
      ),
    );
  }

  group('ReceiptReviewScreen Widget Tests', () {
    testWidgets('renders empty state when no parsed receipt is provided', (tester) async {
      await tester.pumpWidget(buildTestWidget(receipt: null));
      await tester.pumpAndSettle();

      expect(find.text('Periksa struk'), findsOneWidget);
      expect(find.text('Belum ada struk'), findsOneWidget);
      expect(find.text('Pindai struk'), findsOneWidget);

      await tester.tap(find.text('Pindai struk'));
      await tester.pumpAndSettle();

      expect(find.text('Receipt Picker Screen Target'), findsOneWidget);
    });

    testWidgets('pre-populates amount, merchant, category, and date from parsed receipt',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(buildTestWidget(receipt: sampleReceipt));
      await tester.pumpAndSettle();

      expect(find.text('Periksa struk'), findsOneWidget);
      expect(find.text('Tulisan asli di struk'), findsOneWidget);

      // Amount field contains 45.000
      final amountField = tester.widget<TextFormField>(
        find.widgetWithText(TextFormField, 'Total belanja'),
      );
      expect(amountField.controller?.text, '45.000');

      // Merchant field contains INDOMARET
      final merchantField = tester.widget<TextFormField>(
        find.widgetWithText(TextFormField, 'Nama toko'),
      );
      expect(merchantField.controller?.text, 'INDOMARET');

      // The suggested category is selected
      expect(find.text('Kategori, disarankan Belanja'), findsOneWidget);
      expect(
        tester.getSemantics(find.bySemanticsLabel('Belanja')),
        isSemantics(isSelected: true),
      );

      // Default payment method is cash
      expect(
        tester.widget<ChoiceChip>(find.widgetWithText(ChoiceChip, 'Tunai')).selected,
        isTrue,
      );

      // Action buttons
      expect(find.text('Simpan pengeluaran'), findsOneWidget);
      expect(find.text('Lengkapi di formulir'), findsOneWidget);
    });

    testWidgets('saves the edited merchant, amount, and payment method',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(buildTestWidget(receipt: sampleReceipt));
      await tester.pumpAndSettle();

      // Change amount to 60.000
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Total belanja'),
        '60000',
      );

      // Change merchant
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Nama toko'),
        'Alfamidi Dago',
      );

      // Select BCA chip
      final bca = find.widgetWithText(ChoiceChip, 'BCA');
      await tester.ensureVisible(bca);
      await tester.tap(bca);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Simpan pengeluaran'));
      await tester.pumpAndSettle();

      final saved =
          (await db.transactionDao.getTransactionsWithCategory()).single.transaction;
      expect(saved.amount, 60000);
      expect(saved.note, 'Alfamidi Dago');
      expect(saved.source, 'BCA');
    });

    testWidgets('confirms and saves transaction directly to database', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(buildTestWidget(receipt: sampleReceipt));
      await tester.pumpAndSettle();

      // Tap Confirm & Save
      await tester.tap(find.text('Simpan pengeluaran'));
      await tester.pumpAndSettle();

      // Verify transaction in DB
      final transactions = await db.transactionDao.getTransactionsWithCategory();
      expect(transactions.length, 1);
      final savedTx = transactions.first.transaction;
      expect(savedTx.amount, 45000);
      expect(savedTx.type, TransactionType.expense);
      expect(savedTx.categoryId, DefaultCategories.shoppingId);
      expect(savedTx.source, 'Cash');
      expect(savedTx.note, 'INDOMARET');

      // SnackBar displayed
      expect(find.byType(SnackBar), findsOneWidget);
      expect(find.text('Pengeluaran Rp 45.000 dicatat'), findsOneWidget);
    });

    testWidgets('Lengkapi di formulir opens the transaction form', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(buildTestWidget(receipt: sampleReceipt));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Lengkapi di formulir'));
      await tester.pumpAndSettle();

      expect(find.text('Add Transaction Screen Target'), findsOneWidget);
    });
  });
}
