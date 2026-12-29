import 'package:budget_tracker/core/theme/app_theme.dart';
import 'package:budget_tracker/database/app_database.dart';
import 'package:budget_tracker/database/converters/transaction_type.dart';
import 'package:budget_tracker/database/database_provider.dart';
import 'package:budget_tracker/features/budget/presentation/screens/budget_setup_screen.dart';
import 'package:drift/drift.dart' as drift;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// Unmounts the screen after [body], so drift can close its query streams
/// before the database closes.
void testBudgetWidgets(String name, WidgetTesterCallback body) {
  testWidgets(name, (tester) async {
    try {
      await body(tester);
    } finally {
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
    }
  });
}

void main() {
  late AppDatabase db;

  setUp(() async {
    db = AppDatabase.inMemory();

    // Seed test categories
    await db.categoryDao.insertCategory(
      CategoriesCompanion(
        id: const drift.Value('cat-food'),
        name: const drift.Value('Food & Dining'),
        icon: const drift.Value('restaurant'),
        color: const drift.Value(0xFF43A047),
        type: const drift.Value(TransactionType.expense),
        sortOrder: const drift.Value(0),
        createdAt: drift.Value(DateTime.utc(2026, 10, 1)),
      ),
    );
    await db.categoryDao.insertCategory(
      CategoriesCompanion(
        id: const drift.Value('cat-transport'),
        name: const drift.Value('Transportation'),
        icon: const drift.Value('directions_car'),
        color: const drift.Value(0xFF1E88E5),
        type: const drift.Value(TransactionType.expense),
        sortOrder: const drift.Value(1),
        createdAt: drift.Value(DateTime.utc(2026, 10, 1)),
      ),
    );
    await db.categoryDao.insertCategory(
      CategoriesCompanion(
        id: const drift.Value('cat-bills'),
        name: const drift.Value('Bills & Utilities'),
        icon: const drift.Value('receipt_long'),
        color: const drift.Value(0xFFE53935),
        type: const drift.Value(TransactionType.expense),
        sortOrder: const drift.Value(2),
        createdAt: drift.Value(DateTime.utc(2026, 10, 1)),
      ),
    );
  });

  tearDown(() async {
    await db.close();
  });

  Widget createWidget({String initialYearMonth = '2026-10'}) {
    return ProviderScope(
      overrides: [
        databaseProvider.overrideWithValue(db),
      ],
      child: MaterialApp(
        theme: AppTheme.lightTheme,
        home: BudgetSetupScreen(initialYearMonth: initialYearMonth),
      ),
    );
  }

  Future<void> pumpBudgetScreen(WidgetTester tester,
      {String initialYearMonth = '2026-10'}) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(createWidget(initialYearMonth: initialYearMonth));
    await tester.pumpAndSettle();
  }

  group('BudgetSetupScreen presentation', () {
    testBudgetWidgets('renders all screen sections and month switcher header',
        (tester) async {
      await pumpBudgetScreen(tester, initialYearMonth: '2026-10');

      expect(find.text('Atur budget'), findsOneWidget);
      expect(find.text('Oktober 2026'), findsOneWidget);
      expect(find.text('Total budget Oktober 2026'), findsOneWidget);
      expect(find.text('Sudah dibagi Rp 0'), findsOneWidget);
      expect(find.text('Batas per kategori'), findsOneWidget);
      expect(find.text('Simpan budget'), findsOneWidget);
      expect(find.textContaining('Belum ada. Tambahkan batas'), findsOneWidget);
    });

    testBudgetWidgets('navigates previous and next month using chevron buttons',
        (tester) async {
      await pumpBudgetScreen(tester, initialYearMonth: '2026-10');

      expect(find.text('Oktober 2026'), findsOneWidget);

      // Tap previous month
      await tester.tap(find.byTooltip('Bulan sebelumnya'));
      await tester.pumpAndSettle();

      expect(find.text('September 2026'), findsOneWidget);

      // Tap next month twice
      await tester.tap(find.byTooltip('Bulan berikutnya'));
      await tester.pumpAndSettle();
      expect(find.text('Oktober 2026'), findsOneWidget);

      await tester.tap(find.byTooltip('Bulan berikutnya'));
      await tester.pumpAndSettle();
      expect(find.text('November 2026'), findsOneWidget);
    });
  });

  group('BudgetSetupScreen category limits & live summary', () {
    testBudgetWidgets('adds category limit from bottom sheet and removes it',
        (tester) async {
      await pumpBudgetScreen(tester, initialYearMonth: '2026-10');

      // Tap "Tambah"
      await tester.tap(find.text('Tambah'));
      await tester.pumpAndSettle();

      // Bottom sheet appears
      expect(find.text('Pilih kategori'), findsOneWidget);
      expect(find.text('Food & Dining'), findsOneWidget);
      expect(find.text('Transportation'), findsOneWidget);
      expect(find.text('Bills & Utilities'), findsOneWidget);

      // Select Food & Dining
      await tester.tap(find.text('Food & Dining'));
      await tester.pumpAndSettle();

      // Food & Dining is now in the list
      expect(find.text('Food & Dining'), findsOneWidget);
      expect(find.textContaining('Belum ada. Tambahkan batas'), findsNothing);

      // Tap remove category
      await tester.tap(find.byTooltip('Hapus batas Food & Dining'));
      await tester.pumpAndSettle();

      // Food & Dining is removed
      expect(find.text('Food & Dining'), findsNothing);
      expect(find.textContaining('Belum ada. Tambahkan batas'), findsOneWidget);
    });

    testBudgetWidgets('live updates allocation summary and displays warning when overallocated',
        (tester) async {
      await pumpBudgetScreen(tester, initialYearMonth: '2026-10');

      // Set total budget to 2,000,000
      final totalBudgetField =
          find.byType(TextFormField).first;
      await tester.enterText(totalBudgetField, '2000000');
      await tester.pumpAndSettle();

      // Add Food & Dining with 1,500,000
      await tester.tap(find.text('Tambah'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Food & Dining'));
      await tester.pumpAndSettle();

      final categoryFields = find.byType(TextFormField);
      // categoryFields.last is the added category field
      await tester.enterText(categoryFields.last, '1500000');
      await tester.pumpAndSettle();

      // Allocated: 1,500,000, Unallocated: 500,000
      expect(find.text('Sudah dibagi Rp 1.500.000'), findsOneWidget);
      expect(find.text('Belum dibagi Rp 500.000'), findsOneWidget);
      expect(find.textContaining('melebihi total budget'), findsNothing);

      // Now increase category limit to 2,500,000 -> exceeds total 2,000,000 by 500,000
      await tester.enterText(categoryFields.last, '2500000');
      await tester.pumpAndSettle();

      // Warning banner appears
      expect(
        find.text('Batas kategori melebihi total budget sebesar Rp 500.000.'),
        findsOneWidget,
      );
      expect(find.textContaining('Belum dibagi'), findsNothing);
    });
  });

  group('BudgetSetupScreen mutations', () {
    testBudgetWidgets('validates required positive total budget amount on save',
        (tester) async {
      await pumpBudgetScreen(tester, initialYearMonth: '2026-10');

      // Attempt save with empty budget
      await tester.tap(find.text('Simpan budget'));
      await tester.pumpAndSettle();

      expect(find.text('Isi total budget lebih dari Rp 0'), findsOneWidget);
    });

    testBudgetWidgets('successfully saves new budget with category limits to database',
        (tester) async {
      await pumpBudgetScreen(tester, initialYearMonth: '2026-10');

      // Enter total budget: 5,000,000
      await tester.enterText(
        find.byType(TextFormField).first,
        '5000000',
      );
      await tester.pumpAndSettle();

      // Add Food & Dining category limit: 2,000,000
      await tester.tap(find.text('Tambah'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Food & Dining'));
      await tester.pumpAndSettle();

      final categoryFields = find.byType(TextFormField);
      await tester.enterText(categoryFields.last, '2000000');
      await tester.pumpAndSettle();

      // Tap Save Budget
      await tester.tap(find.text('Simpan budget'));
      await tester.pumpAndSettle();

      // Success snackbar appears
      expect(find.text('Budget Oktober 2026 disimpan'), findsOneWidget);

      // Verify in DB
      final savedBudget = await db.budgetDao.getBudgetForMonth('2026-10');
      expect(savedBudget, isNotNull);
      expect(savedBudget!.totalLimit, 5000000);

      final savedLimits =
          await db.budgetDao.getBudgetCategories(savedBudget.id);
      expect(savedLimits.length, 1);
      expect(savedLimits.first.categoryId, 'cat-food');
      expect(savedLimits.first.limitAmount, 2000000);
    });

    testBudgetWidgets('loads existing budget and allows deleting it with confirmation dialog',
        (tester) async {
      // Seed an existing budget for 2026-10
      await db.budgetDao.insertBudgetWithCategories(
        BudgetsCompanion(
          id: const drift.Value('b-existing'),
          yearMonth: const drift.Value('2026-10'),
          totalLimit: const drift.Value(4000000),
          createdAt: drift.Value(DateTime.utc(2026, 10, 1)),
        ),
        [
          const BudgetCategoriesCompanion(
            id: drift.Value('bc-existing-1'),
            budgetId: drift.Value('b-existing'),
            categoryId: drift.Value('cat-food'),
            limitAmount: drift.Value(1500000),
          ),
        ],
      );

      await pumpBudgetScreen(tester, initialYearMonth: '2026-10');

      // Pre-populated data is rendered
      expect(find.text('4.000.000'), findsOneWidget);
      expect(find.text('Food & Dining'), findsOneWidget);
      expect(find.text('1.500.000'), findsOneWidget);

      // Delete button appears in AppBar
      expect(find.byTooltip('Hapus budget'), findsOneWidget);

      // Tap delete
      await tester.tap(find.byTooltip('Hapus budget'));
      await tester.pumpAndSettle();

      // Confirmation dialog appears
      expect(find.text('Hapus budget Oktober 2026?'), findsOneWidget);
      expect(
        find.text(
          'Total budget dan semua batas kategori bulan ini dihapus. '
          'Transaksi Anda tetap tersimpan.',
        ),
        findsOneWidget,
      );

      // Cancel first
      await tester.tap(find.text('Batal'));
      await tester.pumpAndSettle();

      expect(await db.budgetDao.getBudgetForMonth('2026-10'), isNotNull);

      // Tap delete again and confirm
      await tester.tap(find.byTooltip('Hapus budget'));
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(FilledButton, 'Hapus budget'));
      await tester.pumpAndSettle();

      expect(find.text('Budget Oktober 2026 dihapus'), findsOneWidget);
      expect(await db.budgetDao.getBudgetForMonth('2026-10'), isNull);
    });
  });
}
