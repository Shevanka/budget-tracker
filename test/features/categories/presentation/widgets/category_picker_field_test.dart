import 'package:budget_tracker/database/app_database.dart';
import 'package:budget_tracker/database/converters/transaction_type.dart';
import 'package:budget_tracker/features/categories/presentation/widgets/category_picker_field.dart';
import 'package:budget_tracker/features/categories/providers/categories_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final foodCategory = Category(
    id: 'cat-food',
    name: 'Makanan',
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
    name: 'Transportasi',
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
    name: 'Gaji',
    icon: 'payments',
    color: 0xFF2E7D32,
    type: TransactionType.income,
    isDefault: true,
    isActive: true,
    sortOrder: 0,
    createdAt: DateTime.utc(2026, 10, 1),
  );

  Widget createWidget({
    String? selectedCategoryId,
    ValueChanged<Category>? onCategorySelected,
    TransactionType? categoryType,
    String? errorMessage,
    List<Category>? categories,
  }) {
    final allCats = categories ?? [foodCategory, transportCategory, salaryCategory];
    return ProviderScope(
      overrides: [
        activeCategoriesProvider.overrideWith(
          (ref) => Stream.value(allCats),
        ),
        activeCategoriesByTypeProvider.overrideWith(
          (ref, type) => Stream.value(allCats.where((c) => c.type == type).toList()),
        ),
      ],
      child: MaterialApp(
        home: Scaffold(
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: CategoryPickerField(
              selectedCategoryId: selectedCategoryId,
              categoryType: categoryType,
              onCategorySelected: onCategorySelected ?? (_) {},
              errorMessage: errorMessage,
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('renders placeholder when no category is selected', (tester) async {
    await tester.pumpWidget(createWidget());
    await tester.pumpAndSettle();

    expect(find.text('Kategori'), findsOneWidget);
    expect(find.text('Pilih kategori'), findsOneWidget);
  });

  testWidgets('renders error message when provided', (tester) async {
    await tester.pumpWidget(
      createWidget(errorMessage: 'Kategori wajib diisi'),
    );
    await tester.pumpAndSettle();

    expect(find.text('Kategori wajib diisi'), findsOneWidget);
  });

  testWidgets('renders selected category details when categoryId is provided', (tester) async {
    await tester.pumpWidget(createWidget(selectedCategoryId: 'cat-food'));
    await tester.pumpAndSettle();

    expect(find.text('Makanan'), findsOneWidget);
    expect(find.byIcon(Icons.restaurant), findsOneWidget);
  });

  testWidgets('opens modal bottom sheet and selects category on tap', (tester) async {
    Category? picked;

    await tester.pumpWidget(
      createWidget(
        onCategorySelected: (cat) {
          picked = cat;
        },
      ),
    );
    await tester.pumpAndSettle();

    // Tap field to open bottom sheet
    await tester.tap(find.text('Pilih kategori'));
    await tester.pumpAndSettle();

    expect(find.text('Pilih Kategori'), findsOneWidget);
    expect(find.text('Makanan'), findsOneWidget);
    expect(find.text('Transportasi'), findsOneWidget);

    // Tap Transport
    await tester.tap(find.text('Transportasi'));
    await tester.pumpAndSettle();

    // Bottom sheet is closed and category is selected
    expect(find.text('Pilih Kategori'), findsNothing);
    expect(picked, isNotNull);
    expect(picked!.id, 'cat-transport');
  });

  testWidgets('filters categories by income type when categoryType is income', (tester) async {
    await tester.pumpWidget(createWidget(categoryType: TransactionType.income));
    await tester.pumpAndSettle();

    // Tap field to open bottom sheet
    await tester.tap(find.text('Pilih kategori'));
    await tester.pumpAndSettle();

    expect(find.text('Pilih Kategori Pemasukan'), findsOneWidget);
    expect(find.text('Gaji'), findsOneWidget);
    expect(find.text('Makanan'), findsNothing);
    expect(find.text('Transportasi'), findsNothing);
  });
}
