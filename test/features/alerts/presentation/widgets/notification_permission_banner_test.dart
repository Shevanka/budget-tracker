import 'package:budget_tracker/features/alerts/presentation/widgets/notification_permission_banner.dart';
import 'package:budget_tracker/features/alerts/providers/alerts_provider.dart';
import 'package:budget_tracker/features/alerts/services/notification_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockNotificationService extends Mock implements NotificationService {}

void main() {
  late MockNotificationService mockNotificationService;

  setUp(() {
    mockNotificationService = MockNotificationService();
  });

  Widget buildTestWidget({
    List<Override> overrides = const [],
  }) {
    return ProviderScope(
      overrides: [
        notificationServiceProvider.overrideWithValue(mockNotificationService),
        ...overrides,
      ],
      child: const MaterialApp(
        home: Scaffold(
          body: NotificationPermissionBanner(),
        ),
      ),
    );
  }

  group('NotificationPermissionBanner Widget Tests', () {
    testWidgets('renders banner with rationale when permission is not granted',
        (tester) async {
      when(() => mockNotificationService.isPermissionGranted())
          .thenAnswer((_) async => false);

      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      expect(find.text('Nyalakan peringatan budget'), findsOneWidget);
      expect(
        find.text(
          'Anda diberi tahu saat pengeluaran mencapai 80% dan 100% dari budget.',
        ),
        findsOneWidget,
      );
      expect(find.text('Nyalakan'), findsOneWidget);
      expect(find.text('Nanti saja'), findsOneWidget);
    });

    testWidgets('hides banner (SizedBox.shrink) when permission is already granted',
        (tester) async {
      when(() => mockNotificationService.isPermissionGranted())
          .thenAnswer((_) async => true);

      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      expect(find.text('Nyalakan peringatan budget'), findsNothing);
    });

    testWidgets('tapping Nyalakan calls requestPermission and refreshes banner',
        (tester) async {
      when(() => mockNotificationService.isPermissionGranted())
          .thenAnswer((_) async => false);
      when(() => mockNotificationService.requestPermission())
          .thenAnswer((_) async => true);

      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      expect(find.text('Nyalakan'), findsOneWidget);

      await tester.tap(find.text('Nyalakan'));
      await tester.pumpAndSettle();

      verify(() => mockNotificationService.requestPermission()).called(1);
      // Once permission is granted, banner should disappear
      expect(find.text('Nyalakan peringatan budget'), findsNothing);
    });

    testWidgets('tapping Nanti saja dismisses banner for session', (tester) async {
      when(() => mockNotificationService.isPermissionGranted())
          .thenAnswer((_) async => false);

      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      expect(find.text('Nanti saja'), findsOneWidget);

      await tester.tap(find.text('Nanti saja'));
      await tester.pumpAndSettle();

      expect(find.text('Nyalakan peringatan budget'), findsNothing);
    });

    testWidgets('shows snackbar when permission request is denied', (tester) async {
      when(() => mockNotificationService.isPermissionGranted())
          .thenAnswer((_) async => false);
      when(() => mockNotificationService.requestPermission())
          .thenAnswer((_) async => false);

      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      await tester.tap(find.text('Nyalakan'));
      await tester.pumpAndSettle();

      expect(
        find.text(
          'Izin notifikasi belum diberikan. Anda bisa menyalakannya di pengaturan ponsel.',
        ),
        findsOneWidget,
      );
    });
  });
}
