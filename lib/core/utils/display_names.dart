import '../../database/app_database.dart';
import '../../database/converters/transaction_type.dart';
import '../constants/default_categories.dart';

/// Indonesian names for the categories that are seeded in English.
///
/// Only the display changes. The stored names stay as they are because the
/// category suggester and existing data refer to them.
const Map<String, String> _defaultCategoryNames = {
  DefaultCategories.foodName: 'Makanan',
  DefaultCategories.transportName: 'Transportasi',
  DefaultCategories.billsName: 'Tagihan',
  DefaultCategories.shoppingName: 'Belanja',
  DefaultCategories.healthName: 'Kesehatan',
  DefaultCategories.entertainmentName: 'Hiburan',
  DefaultCategories.otherName: 'Lainnya',
  DefaultCategories.salaryName: 'Gaji',
  DefaultCategories.investmentName: 'Investasi',
  DefaultCategories.allowanceName: 'Bonus dan uang saku',
  DefaultCategories.freelanceName: 'Kerja sampingan',
  DefaultCategories.otherIncomeName: 'Pemasukan lain',
};

/// Indonesian name of a seeded category name, or [name] itself.
String defaultCategoryDisplayName(String name) =>
    _defaultCategoryNames[name] ?? name;

extension CategoryDisplayName on Category {
  /// Name to show on screen. Names the user typed are never changed.
  String get displayName =>
      isDefault ? defaultCategoryDisplayName(name) : name;
}

extension TransactionTypeDisplayName on TransactionType {
  String get displayName => switch (this) {
        TransactionType.expense => 'Pengeluaran',
        TransactionType.income => 'Pemasukan',
      };
}

/// Name to store after editing [category] in a form that showed its
/// [CategoryDisplayName.displayName].
String storedCategoryName(Category? category, String input) {
  final typed = input.trim();
  return category != null && typed == category.displayName
      ? category.name
      : typed;
}

const String _cashSource = 'Cash';
const String _cashDisplayName = 'Tunai';

/// Payment source as shown on screen. Cash is stored as "Cash".
String sourceDisplayName(String source) =>
    source.trim().toLowerCase() == _cashSource.toLowerCase()
        ? _cashDisplayName
        : source;

/// Payment source as stored, the inverse of [sourceDisplayName].
String storedSourceName(String input) {
  final typed = input.trim();
  return typed.toLowerCase() == _cashDisplayName.toLowerCase()
      ? _cashSource
      : typed;
}
