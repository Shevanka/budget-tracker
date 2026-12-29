import 'package:budget_tracker/core/constants/default_categories.dart';
import 'package:budget_tracker/core/utils/display_names.dart';
import 'package:budget_tracker/database/app_database.dart';
import 'package:budget_tracker/database/converters/transaction_type.dart';
import 'package:flutter_test/flutter_test.dart';

Category _category(String name, {bool isDefault = true}) => Category(
      id: 'c',
      name: name,
      icon: '1',
      color: 0xFF000000,
      type: TransactionType.expense,
      isDefault: isDefault,
      isActive: true,
      sortOrder: 0,
      createdAt: DateTime.utc(2026),
    );

void main() {
  group('Category.displayName', () {
    test('every seeded category has an Indonesian name', () {
      for (final name in DefaultCategories.allNames) {
        expect(_category(name).displayName, isNot(name), reason: name);
      }
    });

    test('translates seeded names', () {
      expect(_category('Food').displayName, 'Makanan');
      expect(_category('Other Income').displayName, 'Pemasukan lain');
    });

    test('keeps a default category the user renamed', () {
      expect(_category('Jajan').displayName, 'Jajan');
    });

    test('keeps a custom category that shares a seeded name', () {
      expect(_category('Food', isDefault: false).displayName, 'Food');
    });
  });

  group('storedCategoryName', () {
    test('keeps the seeded name when the shown name was not edited', () {
      expect(storedCategoryName(_category('Food'), 'Makanan'), 'Food');
    });

    test('stores what the user typed otherwise', () {
      expect(storedCategoryName(_category('Food'), 'Jajan'), 'Jajan');
      expect(storedCategoryName(null, 'Makanan'), 'Makanan');
    });
  });

  group('payment source names', () {
    test('shows Cash as Tunai and keeps other sources', () {
      expect(sourceDisplayName('Cash'), 'Tunai');
      expect(sourceDisplayName('cash'), 'Tunai');
      expect(sourceDisplayName('BCA'), 'BCA');
    });

    test('stores Tunai as Cash so old and new records match', () {
      expect(storedSourceName(' tunai '), 'Cash');
      expect(storedSourceName('Jenius'), 'Jenius');
    });
  });
}
