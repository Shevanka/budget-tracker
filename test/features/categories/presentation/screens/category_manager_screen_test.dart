import 'dart:async';

import 'package:budget_tracker/database/app_database.dart';
import 'package:budget_tracker/database/converters/transaction_type.dart';
import 'package:budget_tracker/features/categories/presentation/screens/category_manager_screen.dart';
import 'package:budget_tracker/features/categories/providers/categories_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class FakeCategoryController extends CategoryController {
  FakeCategoryController(
    this.categories,
    this.onCategoriesChanged, {
    this.transactionCounts = const {},
  });

  final List<Category> categories;
  final VoidCallback onCategoriesChanged;
  final Map<String, int> transactionCounts;

  @override
  Future<void> build() async {}

  @override
  Future<int> getTransactionCount(String categoryId) async {
    return transactionCounts[categoryId] ?? 0;
  }

  @override
  Future<Category?> createCategory({
    required String name,
    required String icon,
    required int color,
    required TransactionType type,
  }) async {
    final newCat = Category(
      id: 'cat-created',
      name: name,
      icon: icon,
      color: color,
      type: type,
      isDefault: false,
      isActive: true,
      sortOrder: categories.length,
      createdAt: DateTime.utc(2026, 10, 1),
    );
    categories.add(newCat);
    onCategoriesChanged();
    return newCat;
  }

  @override
  Future<bool> updateCategory({
    required String id,
    required String name,
    required String icon,
    required int color,
    required TransactionType type,
  }) async {
    final index = categories.indexWhere((c) => c.id == id);
    if (index != -1) {
      final existing = categories[index];
      categories[index] = existing.copyWith(
        name: name,
        icon: icon,
        color: color,
        type: type,
      );
      onCategoriesChanged();
      return true;
    }
    return false;
  }

  @override
  Future<void> softDeleteCategory(String id) async {
    final count = transactionCounts[id] ?? 0;
    if (count > 0) {
      throw StateError(
        'Cannot delete category linked to $count existing transaction(s)',
      );
    }
    final index = categories.indexWhere((c) => c.id == id);
    if (index != -1) {
      categories[index] = categories[index].copyWith(isActive: false);
      onCategoriesChanged();
    }
  }

  @override
  Future<void> restoreCategory(String id) async {
    final index = categories.indexWhere((c) => c.id == id);
    if (index != -1) {
      categories[index] = categories[index].copyWith(isActive: true);
      onCategoriesChanged();
    }
  }
}

void main() {
  final foodCategory = Category(
    id: 'cat-food',
    name: 'Food & Dining',
    icon: 'restaurant',
    color: 0xFF43A047,
    type: TransactionType.expense,
    isDefault: true,
    isActive: true,
    sortOrder: 0,
    createdAt: DateTime.utc(2026, 10, 1),
  );

  final transportCategory = Category(
    id: 'cat-transport',
    name: 'Transportation',
    icon: 'directions_car',
    color: 0xFF1E88E5,
    type: TransactionType.expense,
    isDefault: true,
    isActive: true,
    sortOrder: 1,
    createdAt: DateTime.utc(2026, 10, 1),
  );

  final salaryCategory = Category(
    id: 'cat-salary',
    name: 'Monthly Salary',
    icon: 'payments',
    color: 0xFF2E7D32,
    type: TransactionType.income,
    isDefault: true,
    isActive: true,
    sortOrder: 0,
    createdAt: DateTime.utc(2026, 10, 1),
  );

  final oldExpenseCategory = Category(
    id: 'cat-old-exp',
    name: 'Archived Subscriptions',
    icon: 'receipt_long',
    color: 0xFFE53935,
    type: TransactionType.expense,
    isDefault: false,
    isActive: false,
    sortOrder: 2,
    createdAt: DateTime.utc(2026, 10, 1),
  );

  Widget createTestWidget({
    List<Category>? initialCats,
    Map<String, int>? transactionCounts,
  }) {
    final currentCats = initialCats ??
        List.of([
          foodCategory,
          transportCategory,
          salaryCategory,
          oldExpenseCategory,
        ]);

    final streamController = StreamController<List<Category>>.broadcast();
    addTearDown(streamController.close);

    void notify() {
      if (!streamController.isClosed) {
        streamController.add(List.of(currentCats));
      }
    }

    return ProviderScope(
      overrides: [
        categoryControllerProvider.overrideWith(
          () => FakeCategoryController(
            currentCats,
            notify,
            transactionCounts: transactionCounts ?? const {},
          ),
        ),
        categoriesByFilterProvider.overrideWith((ref, filter) {
          return Stream.multi((emitter) {
            void emitFiltered() {
              final filtered = currentCats.where((c) {
                if (!filter.includeInactive && !c.isActive) return false;
                if (filter.type != null && c.type != filter.type) return false;
                return true;
              }).toList();
              emitter.add(filtered);
            }

            emitFiltered();
            final sub = streamController.stream.listen((_) => emitFiltered());
            emitter.onCancel = sub.cancel;
          });
        }),
      ],
      child: const MaterialApp(
        home: CategoryManagerScreen(),
      ),
    );
  }

  Future<void> pumpScreen(
    WidgetTester tester, {
    List<Category>? initialCats,
    Map<String, int>? transactionCounts,
  }) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(createTestWidget(
      initialCats: initialCats,
      transactionCounts: transactionCounts,
    ));
    await tester.pumpAndSettle();
  }

  /// Asks to delete Food & Dining from its edit sheet.
  Future<void> openDelete(WidgetTester tester) async {
    await tester.tap(find.text('Food & Dining'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hapus kategori'));
    await tester.pumpAndSettle();
  }

  group('CategoryManagerScreen presentation', () {
    testWidgets('renders category manager screen with type choice and category list', (tester) async {
      await pumpScreen(tester);

      expect(find.text('Kategori'), findsOneWidget);
      expect(find.text('Pengeluaran'), findsOneWidget);
      expect(find.text('Pemasukan'), findsOneWidget);
      expect(find.text('Tambah kategori'), findsOneWidget);

      // Expense is the default: shows Food & Dining and Transportation
      expect(find.text('Food & Dining'), findsOneWidget);
      expect(find.text('Transportation'), findsOneWidget);
      // Income category is hidden while expenses are shown
      expect(find.text('Monthly Salary'), findsNothing);
    });

    testWidgets('switches to income and displays income categories', (tester) async {
      await pumpScreen(tester);

      await tester.tap(find.text('Pemasukan'));
      await tester.pumpAndSettle();

      expect(find.text('Monthly Salary'), findsOneWidget);
      expect(find.text('Food & Dining'), findsNothing);
    });

    testWidgets('lists inactive categories apart, with a way to restore them', (tester) async {
      await pumpScreen(tester);

      expect(find.text('Archived Subscriptions'), findsOneWidget);
      expect(find.text('Tidak dipakai'), findsOneWidget);
      expect(find.text('Pulihkan'), findsOneWidget);
    });

    testWidgets('restore inactive category re-activates it and shows snackbar', (tester) async {
      await pumpScreen(tester);

      await tester.tap(find.text('Pulihkan'));
      await tester.pumpAndSettle();

      expect(find.text('Kategori Archived Subscriptions dipulihkan'), findsOneWidget);
      expect(find.text('Tidak dipakai'), findsNothing);
      expect(find.text('Archived Subscriptions'), findsOneWidget);
    });

    testWidgets('renders empty state when no categories exist for type', (tester) async {
      await pumpScreen(tester, initialCats: []);

      expect(find.text('Belum ada kategori pengeluaran'), findsOneWidget);
    });
  });

  group('CategoryManagerScreen mutations', () {
    testWidgets('adds a new category via the bottom sheet', (tester) async {
      await pumpScreen(tester);

      await tester.tap(find.text('Tambah kategori'));
      await tester.pumpAndSettle();

      // Validate sheet appears
      expect(find.text('Kategori baru'), findsOneWidget);

      // Attempt save with empty name -> validation error
      await tester.tap(find.text('Simpan kategori'));
      await tester.pumpAndSettle();
      expect(find.text('Isi nama kategori'), findsOneWidget);

      // Enter category name
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Nama kategori'),
        'Coffee & Snacks',
      );

      // Save
      await tester.tap(find.text('Simpan kategori'));
      await tester.pumpAndSettle();

      // Category appears in the list
      expect(find.text('Coffee & Snacks'), findsOneWidget);
    });

    testWidgets('edits existing category by tapping it', (tester) async {
      await pumpScreen(tester);

      await tester.tap(find.text('Food & Dining'));
      await tester.pumpAndSettle();

      expect(find.text('Ubah kategori'), findsOneWidget);
      expect(find.text('Simpan perubahan'), findsOneWidget);

      // Change category name
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Nama kategori'),
        'Groceries & Food',
      );

      // Save changes
      await tester.tap(find.text('Simpan perubahan'));
      await tester.pumpAndSettle();

      // Verify updated name in UI
      expect(find.text('Groceries & Food'), findsOneWidget);
    });

    testWidgets('soft-deletes category with confirmation and restores via undo snackbar', (tester) async {
      await pumpScreen(tester);

      await openDelete(tester);

      // Dialog appears
      expect(find.text('Hapus kategori Food & Dining?'), findsOneWidget);
      expect(find.textContaining('tidak bisa dipilih lagi'), findsOneWidget);

      // Cancel first
      await tester.tap(find.text('Batal'));
      await tester.pumpAndSettle();

      expect(find.text('Food & Dining'), findsOneWidget);

      // Tap delete again and confirm
      await openDelete(tester);

      await tester.tap(find.widgetWithText(FilledButton, 'Hapus kategori'));
      await tester.pumpAndSettle();

      // Snackbar appears and the category moves to the unused list
      expect(find.text('Kategori Food & Dining dihapus'), findsOneWidget);
      expect(find.text('Pulihkan'), findsNWidgets(2));

      // Tap Undo
      await tester.tap(find.text('Urungkan'));
      await tester.pumpAndSettle();

      // Category is restored
      expect(find.text('Food & Dining'), findsOneWidget);
      expect(find.text('Pulihkan'), findsOneWidget);
    });

    testWidgets('undo message disappears by itself after a delete', (tester) async {
      await pumpScreen(tester);

      await openDelete(tester);
      await tester.tap(find.widgetWithText(FilledButton, 'Hapus kategori'));
      await tester.pumpAndSettle();
      expect(find.text('Kategori Food & Dining dihapus'), findsOneWidget);

      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      expect(find.text('Kategori Food & Dining dihapus'), findsNothing);
    });

    testWidgets('tapping delete on category with existing transactions shows prevention dialog with count and does not delete', (tester) async {
      await pumpScreen(
        tester,
        transactionCounts: {
          'cat-food': 3,
        },
      );

      await openDelete(tester);

      // Prevention alert dialog appears
      expect(find.text('Food & Dining masih dipakai'), findsOneWidget);
      expect(find.textContaining('Ada 3 transaksi'), findsOneWidget);

      // Dismiss dialog
      await tester.tap(find.text('Tutup'));
      await tester.pumpAndSettle();

      // Dialog is dismissed and Food & Dining is still visible and active
      expect(find.text('Food & Dining masih dipakai'), findsNothing);
      expect(find.text('Food & Dining'), findsOneWidget);
    });
  });
}
