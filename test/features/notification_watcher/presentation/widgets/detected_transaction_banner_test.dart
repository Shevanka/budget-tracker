import 'package:budget_tracker/core/theme/app_theme.dart';
import 'package:budget_tracker/database/app_database.dart';
import 'package:budget_tracker/features/notification_watcher/models/draft_transaction.dart';
import 'package:budget_tracker/features/notification_watcher/models/parsed_notification.dart';
import 'package:budget_tracker/features/notification_watcher/presentation/widgets/detected_transaction_banner.dart';
import 'package:budget_tracker/features/notification_watcher/providers/draft_transaction_provider.dart';
import 'package:budget_tracker/routing/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

void main() {
  DraftTransaction createDraft({
    String id = 'draft-1',
    String packageName = 'com.bca',
    String source = 'BCA',
    int amount = 45000,
    String merchant = 'INDOMARET',
  }) {
    return DraftTransaction(
      log: NotificationLog(
        id: id,
        appPackage: packageName,
        title: source,
        body: 'Pembelian di $merchant Rp $amount',
        receivedAt: DateTime.utc(2026, 10, 30, 14, 0),
        parsed: false,
        transactionId: null,
      ),
      parsed: ParsedNotification(
        amount: amount,
        merchant: merchant,
        source: source,
        rawText: 'Pembelian di $merchant Rp $amount',
        timestamp: DateTime.utc(2026, 10, 30, 14, 0),
      ),
    );
  }

  Widget buildTestWidget({
    required List<DraftTransaction> drafts,
    GoRouter? router,
  }) {
    final defaultRouter = router ??
        GoRouter(
          initialLocation: '/',
          routes: [
            GoRoute(
              path: '/',
              builder: (context, state) => const Scaffold(
                body: DetectedTransactionBanner(),
              ),
            ),
            GoRoute(
              path: AppRoute.smartRecordingReview.path,
              builder: (context, state) => const Scaffold(
                body: Text('Review Screen Page'),
              ),
            ),
          ],
        );

    return ProviderScope(
      overrides: [
        pendingDraftTransactionsProvider.overrideWith((ref) => Stream.value(drafts)),
      ],
      child: MaterialApp.router(
        theme: AppTheme.lightTheme,
        routerConfig: defaultRouter,
      ),
    );
  }

  group('DetectedTransactionBanner Widget Tests', () {
    testWidgets('renders SizedBox.shrink when drafts list is empty', (tester) async {
      await tester.pumpWidget(buildTestWidget(drafts: []));
      await tester.pumpAndSettle();

      expect(find.textContaining('menunggu ditinjau'), findsNothing);
      expect(find.byType(DetectedTransactionBanner), findsOneWidget);
    });

    testWidgets('renders single detected transaction details', (tester) async {
      final draft = createDraft();

      await tester.pumpWidget(buildTestWidget(drafts: [draft]));
      await tester.pumpAndSettle();

      expect(find.text('1 transaksi menunggu ditinjau'), findsOneWidget);
      expect(find.text('INDOMARET Rp 45.000, dari BCA'), findsOneWidget);
    });

    testWidgets('renders multiple detected transactions summary count', (tester) async {
      final draft1 = createDraft(id: 'd1', merchant: 'INDOMARET');
      final draft2 = createDraft(id: 'd2', merchant: 'ALFAMART', source: 'GoPay');

      await tester.pumpWidget(buildTestWidget(drafts: [draft1, draft2]));
      await tester.pumpAndSettle();

      expect(find.text('2 transaksi menunggu ditinjau'), findsOneWidget);
      expect(find.text('Dari notifikasi BCA dan GoPay'), findsOneWidget);
    });

    testWidgets('tapping it navigates to Smart Recording Review Screen', (tester) async {
      final draft = createDraft();

      await tester.pumpWidget(buildTestWidget(drafts: [draft]));
      await tester.pumpAndSettle();

      await tester.tap(find.text('1 transaksi menunggu ditinjau'));
      await tester.pumpAndSettle();

      expect(find.text('Review Screen Page'), findsOneWidget);
    });

    test('joinNames shortens a long list', () {
      expect(joinNames(['BCA']), 'BCA');
      expect(joinNames(['BCA', 'OVO', 'DANA']), 'BCA, OVO, dan DANA');
      expect(joinNames(['BCA', 'OVO', 'DANA', 'BRI']), 'BCA, OVO, dan 2 lainnya');
    });
  });
}
