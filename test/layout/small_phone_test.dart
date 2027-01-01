import 'package:budget_tracker/database/app_database.dart';
import 'package:budget_tracker/routing/app_router.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/real_fonts.dart';
import '../helpers/sample_app.dart';

/// Every screen has to fit on a small phone and with large text.
void main() {
  late AppDatabase db;
  late ProviderContainer container;

  setUpAll(loadRealFonts);

  setUp(() {
    db = AppDatabase.inMemory(seedDefaults: true);
    container = sampleContainer(db);
  });

  tearDown(() async {
    container.dispose();
    await db.close();
  });

  Future<void> openPage(WidgetTester tester, String path) async {
    await insertSampleData(container);
    await tester.pumpWidget(sampleApp(container));
    await tester.pumpAndSettle();
    final router = container.read(appRouterProvider);
    const tabs = {'/dashboard', '/transactions', '/reports', '/settings'};
    if (tabs.contains(path)) {
      router.go(path);
    } else {
      router.push(path);
    }
    await tester.pumpAndSettle();
  }

  Future<void> scrollToEnd(WidgetTester tester) async {
    for (var i = 0; i < 6; i++) {
      await tester.dragFrom(const Offset(160, 400), const Offset(0, -500));
      await tester.pumpAndSettle();
    }
  }

  Future<void> closeApp(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();
  }

  const phones = {
    'a 320 wide phone': (320.0, 1.0),
    'a 360 wide phone with large text': (360.0, 1.3),
  };
  const pages = [
    '/dashboard',
    '/transactions',
    '/transactions/add',
    '/reports',
    '/settings',
    '/categories',
    '/budget/setup',
    '/smart-recording/review',
    '/smart-recording/receipt-picker',
  ];

  for (final MapEntry(key: phone, value: (width, textScale)) in phones.entries) {
    for (final page in pages) {
      testWidgets('$page fits on $phone', (tester) async {
        usePhone(tester, width: width, height: 640, textScale: textScale);
        await openPage(tester, page);
        await scrollToEnd(tester);
        await closeApp(tester);
      });
    }

    for (final page in ['/dashboard', '/reports']) {
      testWidgets('another month of $page fits on $phone', (tester) async {
        usePhone(tester, width: width, height: 640, textScale: textScale);
        await openPage(tester, page);
        await tester.tap(find.byTooltip('Bulan sebelumnya').hitTestable());
        await tester.pumpAndSettle();
        await closeApp(tester);
      });
    }

    testWidgets('a scanned receipt fits on $phone', (tester) async {
      usePhone(tester, width: width, height: 640, textScale: textScale);
      await openPage(tester, '/smart-recording/receipt-picker');
      await tester.ensureVisible(find.text('Pilih dari Galeri'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Pilih dari Galeri'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Tinjau & Konfirmasi Data'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Tinjau & Konfirmasi Data'));
      await tester.pumpAndSettle();
      await scrollToEnd(tester);
      await closeApp(tester);
    });

    testWidgets('budget limits are readable on $phone', (tester) async {
      usePhone(tester, width: width, height: 2400, textScale: textScale);
      await openPage(tester, '/budget/setup');

      final limit = find.widgetWithText(TextFormField, '300.000');
      final editable = tester.renderObject<RenderEditable>(
        find.descendant(
          of: limit,
          matching: find.byWidgetPredicate(
            (w) => w.runtimeType.toString() == '_Editable',
          ),
        ),
      );
      expect(editable.maxScrollExtent, 0, reason: 'the number is cut off');
      await closeApp(tester);
    });
  }
}
