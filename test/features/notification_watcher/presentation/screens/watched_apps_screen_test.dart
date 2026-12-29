import 'package:budget_tracker/features/notification_watcher/constants/watched_apps.dart';
import 'package:budget_tracker/features/notification_watcher/presentation/screens/watched_apps_screen.dart';
import 'package:budget_tracker/features/notification_watcher/providers/notification_watcher_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late ProviderContainer container;

  setUp(() {
    container = ProviderContainer();
    addTearDown(container.dispose);
  });

  Set<String> saved() => container.read(enabledWatchedAppIdsProvider);

  Future<void> openScreen(WidgetTester tester) async {
    // Tall enough to build every row of the lazy list.
    tester.view.physicalSize = const Size(400, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const WatchedAppsScreen(),
                  ),
                ),
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
  }

  Iterable<bool> switches(WidgetTester tester) => tester
      .widgetList<SwitchListTile>(find.byType(SwitchListTile))
      .map((tile) => tile.value);

  Future<void> save(WidgetTester tester) async {
    await tester.tap(find.text('Simpan pilihan'));
    await tester.pumpAndSettle();
  }

  testWidgets('lists every supported app, on by default', (tester) async {
    await openScreen(tester);

    expect(find.text('Bank'), findsOneWidget);
    expect(find.text('E-wallet'), findsOneWidget);
    for (final app in WatchedApps.allApps) {
      expect(find.text(app.name), findsOneWidget);
    }
    expect(switches(tester), hasLength(WatchedApps.allApps.length));
    expect(switches(tester), everyElement(isTrue));
  });

  testWidgets('saves a switched off app only after Simpan pilihan', (tester) async {
    await openScreen(tester);

    await tester.tap(find.text(WatchedApps.bca.name));
    await tester.pumpAndSettle();
    expect(saved(), contains(WatchedApps.bca.id));

    await save(tester);
    expect(saved(), isNot(contains(WatchedApps.bca.id)));
    expect(saved(), hasLength(WatchedApps.allApps.length - 1));
    expect(find.byType(WatchedAppsScreen), findsNothing);
    expect(find.text('Pilihan aplikasi disimpan'), findsOneWidget);
  });

  testWidgets('going back discards the changes', (tester) async {
    await openScreen(tester);

    await tester.tap(find.text('Matikan semua'));
    await tester.pumpAndSettle();
    expect(switches(tester), everyElement(isFalse));

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(saved(), hasLength(WatchedApps.allApps.length));
  });

  testWidgets('Nyalakan semua turns every app back on', (tester) async {
    container.read(enabledWatchedAppIdsProvider.notifier).setAll({});
    await openScreen(tester);
    expect(switches(tester), everyElement(isFalse));

    await tester.tap(find.text('Nyalakan semua'));
    await tester.pumpAndSettle();
    await save(tester);

    expect(saved(), hasLength(WatchedApps.allApps.length));
  });
}
