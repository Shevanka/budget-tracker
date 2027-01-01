import 'dart:io';

import 'package:budget_tracker/core/constants/default_categories.dart';
import 'package:budget_tracker/database/app_database.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

/// Version 1 of the app shipped its default categories in English.
void main() {
  late File file;

  setUp(() {
    final directory = Directory.systemTemp.createTempSync('budget_tracker');
    addTearDown(() => directory.deleteSync(recursive: true));
    file = File('${directory.path}/app.sqlite');
  });

  test('old default names become Indonesian, renamed ones are kept', () async {
    final old = AppDatabase(executor: NativeDatabase(file));
    await old.categoryDao.getAllCategories();
    Future<void> rename(String id, String name) =>
        (old.update(old.categories)..where((t) => t.id.equals(id)))
            .write(CategoriesCompanion(name: Value(name)));
    await rename(DefaultCategories.foodId, 'Food');
    await rename(DefaultCategories.otherIncomeId, 'Other Income');
    await rename(DefaultCategories.billsId, 'Kos & Listrik');
    await old.customStatement('PRAGMA user_version = 1');
    await old.close();

    final upgraded = AppDatabase(executor: NativeDatabase(file));
    addTearDown(upgraded.close);
    final names = {
      for (final c in await upgraded.categoryDao.getAllCategories()) c.id: c.name,
    };

    expect(names[DefaultCategories.foodId], 'Makanan');
    expect(names[DefaultCategories.otherIncomeId], 'Pemasukan Lain');
    expect(names[DefaultCategories.billsId], 'Kos & Listrik');
  });
}
