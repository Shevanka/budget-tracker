import 'package:budget_tracker/core/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AppEmptyState Widget Tests', () {
    testWidgets('renders icon, title, and message correctly', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: AppEmptyState(
              icon: Icons.inbox_rounded,
              title: 'No Data Found',
              message: 'Try searching with different keywords.',
            ),
          ),
        ),
      );

      expect(find.byIcon(Icons.inbox_rounded), findsOneWidget);
      expect(find.text('No Data Found'), findsOneWidget);
      expect(find.text('Try searching with different keywords.'), findsOneWidget);
      expect(find.byType(FilledButton), findsNothing);
    });

    testWidgets('renders action button and triggers callback when tapped', (tester) async {
      var actionTriggered = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AppEmptyState(
              icon: Icons.add_shopping_cart,
              title: 'Empty Cart',
              message: 'Add items to begin shopping.',
              actionLabel: 'Browse Items',
              onAction: () => actionTriggered = true,
            ),
          ),
        ),
      );

      expect(find.text('Browse Items'), findsOneWidget);

      await tester.tap(find.byType(FilledButton));
      await tester.pumpAndSettle();

      expect(actionTriggered, isTrue);
    });
  });

  group('AppErrorState Widget Tests', () {
    testWidgets('renders default title and optional message without a retry button', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: AppErrorState(
              message: 'Network connection lost.',
            ),
          ),
        ),
      );

      expect(find.byIcon(Icons.error_outline), findsOneWidget);
      expect(find.text('Data gagal dimuat'), findsOneWidget);
      expect(find.text('Network connection lost.'), findsOneWidget);
      expect(find.byType(FilledButton), findsNothing);
    });

    testWidgets('renders custom texts with retry button and triggers callback', (tester) async {
      var retryTriggered = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AppErrorState(
              title: 'Database Query Failed',
              message: 'SQLite locked by background transaction.',
              retryLabel: 'Try Again',
              onRetry: () => retryTriggered = true,
            ),
          ),
        ),
      );

      expect(find.text('Database Query Failed'), findsOneWidget);
      expect(find.text('SQLite locked by background transaction.'), findsOneWidget);
      expect(find.text('Try Again'), findsOneWidget);

      await tester.tap(find.text('Try Again'));
      await tester.pumpAndSettle();

      expect(retryTriggered, isTrue);
    });
  });

  group('AppLoadingState Widget Tests', () {
    testWidgets('says what is loading', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: AppLoadingState(
              message: 'Memuat data...',
            ),
          ),
        ),
      );

      expect(find.text('Memuat data...'), findsOneWidget);
    });

    testWidgets('shows the requested number of placeholder rows', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(body: AppLoadingState(rows: 2)),
        ),
      );

      expect(find.byType(Row), findsNWidgets(2));
    });
  });
}
