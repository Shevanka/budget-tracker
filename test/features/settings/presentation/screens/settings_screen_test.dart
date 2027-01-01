import 'package:budget_tracker/database/app_database.dart';
import 'package:budget_tracker/database/database_provider.dart';
import 'package:budget_tracker/features/alerts/providers/alerts_provider.dart';
import 'package:budget_tracker/features/alerts/services/notification_service.dart';
import 'package:budget_tracker/features/notification_watcher/presentation/widgets/notification_access_dialog.dart';
import 'package:budget_tracker/features/notification_watcher/presentation/widgets/watched_apps_dialog.dart';
import 'package:budget_tracker/features/notification_watcher/providers/notification_watcher_provider.dart';
import 'package:budget_tracker/features/notification_watcher/services/notification_listener_wrapper.dart';
import 'package:budget_tracker/features/settings/presentation/screens/settings_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockNotificationService extends Mock implements NotificationService {}

class MockNotificationListenerWrapper extends Mock
    implements NotificationListenerWrapper {}

void main() {
  late AppDatabase db;
  late MockNotificationService mockNotificationService;
  late MockNotificationListenerWrapper mockListenerWrapper;

  setUp(() {
    // Tall enough to lay out every settings tile at once.
    final view = TestWidgetsFlutterBinding.ensureInitialized()
        .platformDispatcher
        .views
        .first;
    view.physicalSize = const Size(800, 2400);
    view.devicePixelRatio = 1;
    addTearDown(view.reset);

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

  Widget buildTestWidget({
    List<Override> overrides = const [],
  }) {
    return ProviderScope(
      overrides: [
        databaseProvider.overrideWithValue(db),
        notificationServiceProvider.overrideWithValue(mockNotificationService),
        notificationListenerWrapperProvider.overrideWithValue(mockListenerWrapper),
        ...overrides,
      ],
      child: const MaterialApp(
        home: SettingsScreen(),
      ),
    );
  }

  group('SettingsScreen Widget & Permission Tests', () {
    testWidgets('renders all settings options and notification switch in disabled state',
        (tester) async {
      when(() => mockNotificationService.isPermissionGranted())
          .thenAnswer((_) async => false);

      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      expect(find.text('Kategori'), findsOneWidget);
      expect(find.text('Atur Anggaran'), findsOneWidget);
      expect(find.text('Tinjau Transaksi Terdeteksi'), findsOneWidget);
      expect(find.text('Notifikasi Anggaran'), findsOneWidget);
      expect(
        find.text('Nonaktif — ketuk untuk memberi izin notifikasi'),
        findsOneWidget,
      );

      final alertSwitch = find.descendant(
        of: find.widgetWithText(SwitchListTile, 'Notifikasi Anggaran'),
        matching: find.byType(Switch),
      );
      expect(tester.widget<Switch>(alertSwitch).value, isFalse);

      final testAlertTile = tester.widget<ListTile>(
        find.widgetWithText(ListTile, 'Coba Peringatan Anggaran'),
      );
      expect(testAlertTile.enabled, isFalse);
    });

    testWidgets('renders notification switch in enabled state when permission granted',
        (tester) async {
      when(() => mockNotificationService.isPermissionGranted())
          .thenAnswer((_) async => true);

      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      expect(find.text('Notifikasi Anggaran'), findsOneWidget);
      expect(
        find.text('Aktif — peringatan saat 80% dan 100%'),
        findsOneWidget,
      );

      final alertSwitch = find.descendant(
        of: find.widgetWithText(SwitchListTile, 'Notifikasi Anggaran'),
        matching: find.byType(Switch),
      );
      expect(tester.widget<Switch>(alertSwitch).value, isTrue);

      final testAlertTile = tester.widget<ListTile>(
        find.widgetWithText(ListTile, 'Coba Peringatan Anggaran'),
      );
      expect(testAlertTile.enabled, isTrue);
    });

    testWidgets('toggling alert switch ON requests notification permission',
        (tester) async {
      when(() => mockNotificationService.isPermissionGranted())
          .thenAnswer((_) async => false);
      when(() => mockNotificationService.requestPermission())
          .thenAnswer((_) async => true);

      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      final alertSwitch = find.descendant(
        of: find.widgetWithText(SwitchListTile, 'Notifikasi Anggaran'),
        matching: find.byType(Switch),
      );
      await tester.tap(alertSwitch);
      await tester.pumpAndSettle();

      verify(() => mockNotificationService.requestPermission()).called(1);
    });

    testWidgets('tapping Test Budget Alert sends test warning notification when enabled',
        (tester) async {
      when(() => mockNotificationService.isPermissionGranted())
          .thenAnswer((_) async => true);
      when(
        () => mockNotificationService.showBudgetWarning(
          id: any(named: 'id'),
          title: any(named: 'title'),
          body: any(named: 'body'),
        ),
      ).thenAnswer((_) async {});

      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      await tester.tap(find.text('Coba Peringatan Anggaran'));
      await tester.pumpAndSettle();

      verify(
        () => mockNotificationService.showBudgetWarning(
          id: 999999,
          title: 'Peringatan Anggaran: Simulasi',
          body:
              'Pengeluaran untuk Makanan telah mencapai 85% (Rp 850.000 dari Rp 1.000.000).',
        ),
      ).called(1);

      expect(find.byType(SnackBar), findsOneWidget);
      expect(find.text('Contoh notifikasi terkirim!'), findsOneWidget);
    });

    testWidgets('renders daily spending reminder switch and toggles state', (tester) async {
      when(() => mockNotificationService.isPermissionGranted()).thenAnswer((_) async => true);

      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.text('Pengingat Harian'),
        50,
        scrollable: find.byType(Scrollable).first,
      );

      expect(find.text('Pengingat Harian'), findsOneWidget);
      expect(find.textContaining('Aktif pukul 8:00 PM'), findsOneWidget);

      final reminderSwitch = find.descendant(
        of: find.widgetWithText(SwitchListTile, 'Pengingat Harian'),
        matching: find.byType(Switch),
      );
      expect(reminderSwitch, findsOneWidget);

      // Toggle OFF
      await tester.tap(reminderSwitch);
      await tester.pumpAndSettle();

      expect(find.textContaining('Nonaktif — nyalakan untuk diingatkan'), findsOneWidget);
    });

    testWidgets('the reminder time can be changed', (tester) async {
      when(() => mockNotificationService.isPermissionGranted()).thenAnswer((_) async => true);
      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Jam Pengingat'),
        50,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('8:00 PM'), findsOneWidget);

      await tester.tap(find.text('Jam Pengingat'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('AM'));
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();

      expect(find.text('8:00 AM'), findsOneWidget);
    });

    testWidgets('the reminder asks for notification permission when missing', (tester) async {
      when(() => mockNotificationService.isPermissionGranted()).thenAnswer((_) async => false);
      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Pengingat Harian'),
        50,
        scrollable: find.byType(Scrollable).first,
      );

      expect(find.textContaining('Perlu izin notifikasi'), findsOneWidget);
      expect(find.textContaining('Aktif pukul'), findsNothing);
    });

    testWidgets('tapping Test Spending Reminder evaluates and displays confirmation snackbar', (tester) async {
      when(() => mockNotificationService.isPermissionGranted()).thenAnswer((_) async => true);
      when(
        () => mockNotificationService.showReminder(
          id: any(named: 'id'),
          title: any(named: 'title'),
          body: any(named: 'body'),
          payload: any(named: 'payload'),
        ),
      ).thenAnswer((_) async {});

      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.text('Coba Pengingat Harian'),
        50,
        scrollable: find.byType(Scrollable).first,
      );

      expect(find.text('Coba Pengingat Harian'), findsOneWidget);
      await tester.tap(find.text('Coba Pengingat Harian'));
      await tester.pumpAndSettle();

      expect(find.byType(SnackBar), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(SnackBar),
          matching: find.textContaining('terkirim'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('renders Notification Watcher section with access status',
        (tester) async {
      when(() => mockNotificationService.isPermissionGranted())
          .thenAnswer((_) async => true);
      when(() => mockListenerWrapper.isPermissionGranted())
          .thenAnswer((_) async => false);

      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      // Scroll to reveal Notification Watcher section
      await tester.drag(find.byType(ListView), const Offset(0, -300));
      await tester.pumpAndSettle();

      expect(find.text('Catat Otomatis dari Notifikasi'), findsOneWidget);
      expect(find.text('Pantau Bank & E-Wallet'), findsOneWidget);
      expect(find.text('Status Akses Notifikasi'), findsOneWidget);
      expect(
        find.text('Perlu izin — ketuk untuk memberi Akses Notifikasi'),
        findsOneWidget,
      );
      expect(find.text('Izinkan'), findsOneWidget);
    });

    testWidgets('toggling Bank & E-Wallet Watcher when access not granted shows dialog',
        (tester) async {
      when(() => mockNotificationService.isPermissionGranted())
          .thenAnswer((_) async => true);
      when(() => mockListenerWrapper.isPermissionGranted())
          .thenAnswer((_) async => false);

      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      // Scroll to reveal Notification Watcher section
      await tester.drag(find.byType(ListView), const Offset(0, -300));
      await tester.pumpAndSettle();

      // Find the watcher switch
      final watcherSwitch = find.descendant(
        of: find.widgetWithText(SwitchListTile, 'Pantau Bank & E-Wallet'),
        matching: find.byType(Switch),
      );
      expect(watcherSwitch, findsOneWidget);

      await tester.tap(watcherSwitch);
      await tester.pumpAndSettle();

      // Should open NotificationAccessDialog
      expect(find.byType(NotificationAccessDialog), findsOneWidget);
      expect(find.text('Akses Notifikasi'), findsOneWidget);
    });

    testWidgets('toggling Bank & E-Wallet Watcher when access granted toggles enabled state',
        (tester) async {
      when(() => mockNotificationService.isPermissionGranted())
          .thenAnswer((_) async => true);
      when(() => mockListenerWrapper.isPermissionGranted())
          .thenAnswer((_) async => true);

      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      // Scroll to reveal Notification Watcher section
      await tester.drag(find.byType(ListView), const Offset(0, -300));
      await tester.pumpAndSettle();

      expect(
        find.text('Diizinkan — pasif dan hemat baterai'),
        findsOneWidget,
      );

      final watcherSwitch = find.descendant(
        of: find.widgetWithText(SwitchListTile, 'Pantau Bank & E-Wallet'),
        matching: find.byType(Switch),
      );
      expect(watcherSwitch, findsOneWidget);

      await tester.tap(watcherSwitch);
      await tester.pumpAndSettle();

      expect(
        find.text('Aktif — membaca BCA, Mandiri, BNI, GoPay, dll.'),
        findsOneWidget,
      );
    });

    testWidgets('renders Watched Applications tile and opens WatchedAppsDialog on tap',
        (tester) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      // Scroll to bottom
      await tester.drag(find.byType(ListView), const Offset(0, -400));
      await tester.pumpAndSettle();

      expect(find.text('Aplikasi yang Dipantau'), findsOneWidget);
      expect(
        find.text('Semua 18 bank & e-wallet aktif (BCA, Mandiri, GoPay, dll.)'),
        findsOneWidget,
      );
      expect(find.text('18'), findsOneWidget);

      // Tap Watched Applications
      await tester.tap(find.text('Aplikasi yang Dipantau'));
      await tester.pumpAndSettle();

      expect(find.byType(WatchedAppsDialog), findsOneWidget);
    });

    testWidgets('renders Watched Applications tile with partial count when apps are disabled',
        (tester) async {
      await tester.pumpWidget(
        buildTestWidget(
          overrides: [
            enabledWatchedAppIdsProvider.overrideWith(
              () => _TestCustomWatchedAppsNotifier({'bca', 'gopay'}),
            ),
          ],
        ),
      );
      await tester.pumpAndSettle();

      await tester.drag(find.byType(ListView), const Offset(0, -400));
      await tester.pumpAndSettle();

      expect(find.text('2 dari 18 bank & e-wallet aktif'), findsOneWidget);
      expect(find.text('2'), findsOneWidget);
    });
  });
}

class _TestCustomWatchedAppsNotifier extends EnabledWatchedAppsNotifier {
  final Set<String> _initial;
  _TestCustomWatchedAppsNotifier(this._initial);

  @override
  Set<String> build() => _initial;
}
