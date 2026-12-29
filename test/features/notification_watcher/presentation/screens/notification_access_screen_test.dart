import 'package:budget_tracker/features/notification_watcher/presentation/screens/notification_access_screen.dart';
import 'package:budget_tracker/features/notification_watcher/providers/notification_watcher_provider.dart';
import 'package:budget_tracker/features/notification_watcher/services/notification_listener_wrapper.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockNotificationListenerWrapper extends Mock
    implements NotificationListenerWrapper {}

void main() {
  late MockNotificationListenerWrapper wrapper;
  late ProviderContainer container;
  var hasAccess = false;

  setUp(() {
    hasAccess = false;
    wrapper = MockNotificationListenerWrapper();
    when(() => wrapper.isPermissionGranted()).thenAnswer((_) async => hasAccess);
    when(() => wrapper.requestPermission()).thenAnswer((_) async => hasAccess);
    container = ProviderContainer(
      overrides: [
        notificationListenerWrapperProvider.overrideWithValue(wrapper),
      ],
    );
    addTearDown(container.dispose);
  });

  Future<void> openScreen(WidgetTester tester) async {
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const NotificationAccessScreen(),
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

  bool watcherOn() => container.read(notificationWatcherEnabledProvider);

  testWidgets('explains privacy before asking for access', (tester) async {
    await openScreen(tester);

    expect(find.text('Tetap di ponsel Anda'), findsOneWidget);
    expect(find.text('Hanya aplikasi pilihan Anda'), findsOneWidget);
    expect(find.text('Bisa dicabut kapan saja'), findsOneWidget);
    verifyNever(() => wrapper.requestPermission());
  });

  testWidgets('Nanti saja closes without asking for access', (tester) async {
    await openScreen(tester);

    await tester.tap(find.text('Nanti saja'));
    await tester.pumpAndSettle();

    expect(find.byType(NotificationAccessScreen), findsNothing);
    expect(watcherOn(), isFalse);
    verifyNever(() => wrapper.requestPermission());
  });

  testWidgets('stays open when access is not granted', (tester) async {
    await openScreen(tester);

    await tester.tap(find.text('Buka pengaturan izin'));
    await tester.pumpAndSettle();

    verify(() => wrapper.requestPermission()).called(1);
    expect(find.byType(NotificationAccessScreen), findsOneWidget);
    expect(watcherOn(), isFalse);
  });

  testWidgets('turns the watcher on when coming back with access', (tester) async {
    await openScreen(tester);
    await tester.tap(find.text('Buka pengaturan izin'));
    await tester.pumpAndSettle();

    hasAccess = true;
    tester.binding
      ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
      ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();

    expect(watcherOn(), isTrue);
    expect(find.byType(NotificationAccessScreen), findsNothing);
    expect(find.text('Catat otomatis sudah menyala'), findsOneWidget);
  });

  testWidgets('leaves a watcher that was turned off alone when access exists', (tester) async {
    hasAccess = true;
    await openScreen(tester);

    await tester.tap(find.text('Buka pengaturan izin'));
    await tester.pumpAndSettle();

    expect(watcherOn(), isFalse);
    expect(find.byType(NotificationAccessScreen), findsOneWidget);
  });
}
