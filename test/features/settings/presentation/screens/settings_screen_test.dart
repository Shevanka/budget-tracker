import 'package:budget_tracker/database/app_database.dart';
import 'package:budget_tracker/database/database_provider.dart';
import 'package:budget_tracker/features/alerts/providers/alerts_provider.dart';
import 'package:budget_tracker/features/alerts/services/notification_service.dart';
import 'package:budget_tracker/features/notification_watcher/providers/notification_watcher_provider.dart';
import 'package:budget_tracker/features/notification_watcher/services/notification_listener_wrapper.dart';
import 'package:budget_tracker/features/settings/presentation/screens/settings_screen.dart';
import 'package:budget_tracker/routing/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

class MockNotificationService extends Mock implements NotificationService {}

class MockNotificationListenerWrapper extends Mock
    implements NotificationListenerWrapper {}

void main() {
  late AppDatabase db;
  late MockNotificationService mockNotificationService;
  late MockNotificationListenerWrapper mockListenerWrapper;

  setUp(() {
    db = AppDatabase.inMemory(seedDefaults: true);
    mockNotificationService = MockNotificationService();
    mockListenerWrapper = MockNotificationListenerWrapper();

    when(() => mockListenerWrapper.isPermissionGranted()).thenAnswer((_) async => false);
    when(() => mockListenerWrapper.requestPermission()).thenAnswer((_) async => true);
    when(() => mockNotificationService.cancel(any())).thenAnswer((_) async {});
  });

  tearDown(() async {
    await db.close();
  });

  Future<void> pumpSettings(
    WidgetTester tester, {
    bool alertsAllowed = true,
    bool hasAccess = false,
    List<Override> overrides = const [],
  }) async {
    // Tall enough to show the whole list.
    tester.view.physicalSize = const Size(400, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    when(() => mockNotificationService.isPermissionGranted())
        .thenAnswer((_) async => alertsAllowed);
    when(() => mockListenerWrapper.isPermissionGranted())
        .thenAnswer((_) async => hasAccess);

    final router = GoRouter(
      routes: [
        GoRoute(path: '/', builder: (_, _) => const SettingsScreen()),
        for (final route in [
          AppRoute.budgetSetup,
          AppRoute.categoryManager,
          AppRoute.notificationAccess,
          AppRoute.watchedApps,
          AppRoute.smartRecordingReview,
        ])
          GoRoute(
            path: route.path,
            builder: (_, _) => Scaffold(body: Text('Target ${route.path}')),
          ),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          notificationServiceProvider.overrideWithValue(mockNotificationService),
          notificationListenerWrapperProvider.overrideWithValue(mockListenerWrapper),
          ...overrides,
        ],
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();
  }

  // Lets drift close its query streams before the test ends.
  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  }

  Finder row(String title) => find.widgetWithText(ListTile, title);
  bool isOn(WidgetTester tester, String title) => tester
      .widget<SwitchListTile>(find.widgetWithText(SwitchListTile, title))
      .value;

  group('SettingsScreen', () {
    testWidgets('summarises budget, categories, and drafts', (tester) async {
      await pumpSettings(tester);

      expect(find.textContaining('Belum diatur untuk'), findsOneWidget);
      expect(find.text('7 pengeluaran, 5 pemasukan'), findsOneWidget);
      expect(find.text('Tidak ada yang menunggu'), findsOneWidget);
      await close(tester);
    });

    for (final (title, route) in [
      ('Budget bulanan', AppRoute.budgetSetup),
      ('Kategori', AppRoute.categoryManager),
      ('Izin akses notifikasi', AppRoute.notificationAccess),
      ('Aplikasi yang dibaca', AppRoute.watchedApps),
      ('Tinjau transaksi', AppRoute.smartRecordingReview),
    ]) {
      testWidgets('$title opens ${route.path}', (tester) async {
        await pumpSettings(tester);

        await tester.tap(find.text(title));
        await tester.pumpAndSettle();

        expect(find.text('Target ${route.path}'), findsOneWidget);
        await close(tester);
      });
    }

    testWidgets('samples are disabled while notifications are not allowed', (tester) async {
      await pumpSettings(tester, alertsAllowed: false);

      expect(isOn(tester, 'Peringatan budget'), isFalse);
      for (final title in [
        'Kirim contoh peringatan budget',
        'Kirim contoh pengingat harian',
      ]) {
        expect(tester.widget<ListTile>(row(title)).enabled, isFalse);
      }
      expect(find.text('Nyalakan Peringatan budget dulu'), findsNWidgets(2));
      await close(tester);
    });

    testWidgets('samples are enabled once notifications are allowed', (tester) async {
      await pumpSettings(tester);

      expect(isOn(tester, 'Peringatan budget'), isTrue);
      expect(
        tester.widget<ListTile>(row('Kirim contoh peringatan budget')).enabled,
        isTrue,
      );
      await close(tester);
    });

    testWidgets('turning budget alerts on asks for permission', (tester) async {
      when(() => mockNotificationService.requestPermission())
          .thenAnswer((_) async => true);
      await pumpSettings(tester, alertsAllowed: false);

      await tester.tap(find.text('Peringatan budget'));
      await tester.pumpAndSettle();

      verify(() => mockNotificationService.requestPermission()).called(1);
      expect(isOn(tester, 'Peringatan budget'), isTrue);
      await close(tester);
    });

    testWidgets('says what to do when the permission is refused', (tester) async {
      when(() => mockNotificationService.requestPermission())
          .thenAnswer((_) async => false);
      await pumpSettings(tester, alertsAllowed: false);

      await tester.tap(find.text('Peringatan budget'));
      await tester.pumpAndSettle();

      expect(
        find.text('Izin notifikasi belum diberikan. Nyalakan di pengaturan ponsel.'),
        findsOneWidget,
      );
      await close(tester);
    });

    testWidgets('sends a sample budget alert', (tester) async {
      when(
        () => mockNotificationService.showBudgetWarning(
          id: any(named: 'id'),
          title: any(named: 'title'),
          body: any(named: 'body'),
        ),
      ).thenAnswer((_) async {});
      await pumpSettings(tester);

      await tester.tap(find.text('Kirim contoh peringatan budget'));
      await tester.pumpAndSettle();

      verify(
        () => mockNotificationService.showBudgetWarning(
          id: 999999,
          title: 'Contoh peringatan budget',
          body: 'Pengeluaran untuk Makanan telah mencapai 85% (Rp 850.000 dari Rp 1.000.000).',
        ),
      ).called(1);
      expect(find.text('Contoh peringatan dikirim'), findsOneWidget);
      await close(tester);
    });

    testWidgets('sends a sample daily reminder', (tester) async {
      when(
        () => mockNotificationService.showReminder(
          id: any(named: 'id'),
          title: any(named: 'title'),
          body: any(named: 'body'),
          payload: any(named: 'payload'),
        ),
      ).thenAnswer((_) async {});
      await pumpSettings(tester);

      await tester.tap(find.text('Kirim contoh pengingat harian'));
      await tester.pumpAndSettle();

      verify(
        () => mockNotificationService.showReminder(
          id: any(named: 'id'),
          title: any(named: 'title'),
          body: any(named: 'body'),
          payload: any(named: 'payload'),
        ),
      ).called(1);
      expect(find.text('Contoh pengingat dikirim'), findsOneWidget);
      await close(tester);
    });

    testWidgets('daily reminder shows its time and can be turned off', (tester) async {
      await pumpSettings(tester);
      expect(
        find.text('Pukul 20.00, jika belum ada pengeluaran tercatat'),
        findsOneWidget,
      );
      expect(isOn(tester, 'Pengingat harian'), isTrue);

      await tester.tap(find.text('Pengingat harian'));
      await tester.pumpAndSettle();

      expect(isOn(tester, 'Pengingat harian'), isFalse);
      await close(tester);
    });

    testWidgets('turning the watcher on without access explains the access first', (tester) async {
      await pumpSettings(tester);
      expect(find.text('Belum diizinkan'), findsOneWidget);

      await tester.tap(find.text('Baca notifikasi bank'));
      await tester.pumpAndSettle();

      expect(
        find.text('Target ${AppRoute.notificationAccess.path}'),
        findsOneWidget,
      );
      await close(tester);
    });

    testWidgets('the watcher toggles directly once access is granted', (tester) async {
      await pumpSettings(tester, hasAccess: true);
      expect(find.text('Sudah diizinkan'), findsOneWidget);
      expect(isOn(tester, 'Baca notifikasi bank'), isFalse);

      await tester.tap(find.text('Baca notifikasi bank'));
      await tester.pumpAndSettle();

      expect(isOn(tester, 'Baca notifikasi bank'), isTrue);
      await close(tester);
    });

    testWidgets('counts the apps that are read', (tester) async {
      await pumpSettings(tester);
      expect(find.text('18 bank dan e-wallet'), findsOneWidget);
      await close(tester);
    });

    testWidgets('counts a partial choice of apps', (tester) async {
      await pumpSettings(
        tester,
        overrides: [
          enabledWatchedAppIdsProvider.overrideWith(
            () => _TestCustomWatchedAppsNotifier({'bca', 'gopay'}),
          ),
        ],
      );
      expect(find.text('2 dari 18 bank dan e-wallet'), findsOneWidget);
      await close(tester);
    });
  });
}

class _TestCustomWatchedAppsNotifier extends EnabledWatchedAppsNotifier {
  final Set<String> _initial;
  _TestCustomWatchedAppsNotifier(this._initial);

  @override
  Set<String> build() => _initial;
}
