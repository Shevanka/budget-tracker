// Renders the real screens with sample data and saves them as images.
//
//   flutter test tool/screenshots/screenshots_test.dart
//
// Options (environment variables):
//   SCREENSHOT_DIR  target folder, default docs/images
//   SCREEN_WIDTH    logical width of the phone, default 393
//   TEXT_SCALE      font size setting of the phone, default 1.0
import 'dart:io';
import 'dart:ui' as ui;

import 'package:budget_tracker/core/utils/app_locale.dart';
import 'package:budget_tracker/database/app_database.dart';
import 'package:budget_tracker/routing/app_router.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../test/helpers/real_fonts.dart';
import '../../test/helpers/sample_app.dart';

final _directory = Platform.environment['SCREENSHOT_DIR'] ?? 'docs/images';
final _width = double.parse(Platform.environment['SCREEN_WIDTH'] ?? '393');
final _textScale = double.parse(Platform.environment['TEXT_SCALE'] ?? '1');
const _height = 852.0;

void main() {
  late AppDatabase db;
  late ProviderContainer container;

  setUpAll(() async {
    await useIndonesianLocale();
    await loadRealFonts();
  });

  setUp(() async {
    debugDisableShadows = false;
    db = AppDatabase.inMemory(seedDefaults: true);
    container = sampleContainer(db);
  });

  tearDown(() async {
    container.dispose();
    await db.close();
  });

  Future<void> openApp(WidgetTester tester, {bool withData = true}) async {
    usePhone(tester, width: _width, height: _height, textScale: _textScale);
    if (withData) await insertSampleData(container);
    await tester.pumpWidget(sampleApp(container));
    await tester.pumpAndSettle();
  }

  Future<void> closeApp(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();
    debugDisableShadows = true;
  }

  Future<void> save(WidgetTester tester, String name) async {
    await tester.pumpAndSettle();
    await tester.runAsync(() async {
      final view = RendererBinding.instance.renderViews.first;
      final layer = view.debugLayer! as OffsetLayer;
      final image = await layer.toImage(
        Offset.zero & tester.view.physicalSize,
      );
      final png = await image.toByteData(format: ui.ImageByteFormat.png);
      final file = File('$_directory/$name.png');
      await file.create(recursive: true);
      await file.writeAsBytes(png!.buffer.asUint8List());
    });
  }

  Future<void> scroll(WidgetTester tester, double distance) async {
    await tester.drag(find.byType(Scrollable).first, Offset(0, -distance));
    await tester.pumpAndSettle();
  }

  void go(String path) => container.read(appRouterProvider).go(path);
  void push(String path) => container.read(appRouterProvider).push(path);

  testWidgets('dashboard', (tester) async {
    await openApp(tester);
    await save(tester, 'dashboard');
    await scroll(tester, 520);
    await save(tester, 'dashboard-budget');
    await scroll(tester, 2000);
    await save(tester, 'dashboard-recent');
    await closeApp(tester);
  });

  testWidgets('empty dashboard', (tester) async {
    await openApp(tester, withData: false);
    await save(tester, 'dashboard-empty');
    await closeApp(tester);
  });

  testWidgets('detected transactions', (tester) async {
    await openApp(tester);
    push('/smart-recording/review');
    await save(tester, 'review');
    await tester.tap(find.text('Konfirmasi').first);
    await tester.pumpAndSettle();
    await save(tester, 'review-confirmed');
    await closeApp(tester);
  });

  testWidgets('transaction list', (tester) async {
    await openApp(tester);
    go('/transactions');
    await save(tester, 'transactions');
    await closeApp(tester);
  });

  testWidgets('transaction form', (tester) async {
    await openApp(tester);
    push('/transactions/add');
    await tester.pumpAndSettle();
    await save(tester, 'form-empty');
    await tester.enterText(find.byType(TextFormField).first, '25000');
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).last, 'Kopi sama teman');
    tester.testTextInput.hide();
    await save(tester, 'form');
    await tester.ensureVisible(find.text('Simpan Transaksi'));
    await save(tester, 'form-bottom');
    await closeApp(tester);
  });

  testWidgets('receipt scan', (tester) async {
    await openApp(tester);
    push('/smart-recording/receipt-picker');
    await save(tester, 'receipt-picker');
    await tester.tap(find.text('Pilih dari Galeri'));
    await save(tester, 'receipt-result');
    await tester.ensureVisible(find.text('Tinjau & Konfirmasi Data'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tinjau & Konfirmasi Data'));
    await save(tester, 'receipt-review');
    await closeApp(tester);
  });

  testWidgets('reports', (tester) async {
    await openApp(tester);
    go('/reports');
    await save(tester, 'reports');
    await scroll(tester, 560);
    await save(tester, 'reports-daily');
    await scroll(tester, 2000);
    await save(tester, 'reports-categories');
    await closeApp(tester);
  });

  testWidgets('budget setup', (tester) async {
    await openApp(tester);
    push('/budget/setup');
    await save(tester, 'budget');
    await scroll(tester, 2000);
    await save(tester, 'budget-bottom');
    await closeApp(tester);
  });

  testWidgets('categories', (tester) async {
    await openApp(tester);
    push('/categories');
    await save(tester, 'categories');
    await tester.tap(find.text('Tambah Kategori').last);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, 'Kopi');
    tester.testTextInput.hide();
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.local_cafe));
    await save(tester, 'category-form');
    await closeApp(tester);
  });

  testWidgets('settings', (tester) async {
    await openApp(tester);
    go('/settings');
    await save(tester, 'settings');
    await scroll(tester, 2000);
    await save(tester, 'settings-watcher');
    await closeApp(tester);
  });
}
