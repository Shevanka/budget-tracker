import 'package:budget_tracker/core/constants/default_categories.dart';
import 'package:budget_tracker/core/services/preferences_service.dart';
import 'package:budget_tracker/core/utils/year_month_utils.dart';
import 'package:budget_tracker/database/app_database.dart';
import 'package:budget_tracker/database/converters/transaction_type.dart';
import 'package:budget_tracker/database/database_provider.dart';
import 'package:budget_tracker/features/alerts/providers/alerts_provider.dart';
import 'package:budget_tracker/features/alerts/services/notification_service.dart';
import 'package:budget_tracker/features/budget/providers/budget_provider.dart';
import 'package:budget_tracker/features/transactions/providers/transactions_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class FakeNotificationService extends Fake implements NotificationService {
  final List<String> shown = [];

  @override
  Future<void> showBudgetWarning({
    required int id,
    required String title,
    required String body,
    String? payload,
  }) async =>
      shown.add('80');

  @override
  Future<void> showBudgetExceeded({
    required int id,
    required String title,
    required String body,
    String? payload,
  }) async =>
      shown.add('100');
}

void main() {
  late AppDatabase db;
  late FakeNotificationService notifications;
  late InMemoryPreferencesService preferences;
  final month = YearMonthUtils.currentYearMonth();

  setUp(() {
    db = AppDatabase.inMemory(seedDefaults: true);
    notifications = FakeNotificationService();
    preferences = InMemoryPreferencesService();
  });

  tearDown(() => db.close());

  /// Starts the app: the database and preferences stay, memory is empty.
  ProviderContainer startApp() {
    final container = ProviderContainer(
      overrides: [
        databaseProvider.overrideWithValue(db),
        notificationServiceProvider.overrideWithValue(notifications),
        preferencesServiceProvider.overrideWithValue(preferences),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  Future<void> setBudget(ProviderContainer app, int total) => app
      .read(budgetControllerProvider.notifier)
      .saveBudget(yearMonth: month, totalLimit: total, categoryLimits: {});

  Future<void> spend(ProviderContainer app, int amount) =>
      app.read(transactionControllerProvider.notifier).createTransaction(
            amount: amount,
            type: TransactionType.expense,
            categoryId: DefaultCategories.foodId,
            source: 'Tunai',
            date: DateTime.now(),
          );

  test('an alert is not repeated after the app restarts', () async {
    final first = startApp();
    await setBudget(first, 100000);
    await spend(first, 85000);
    expect(notifications.shown, ['80']);

    await spend(startApp(), 1000);

    expect(notifications.shown, ['80']);
  });

  test('raising the budget arms the alert again', () async {
    final app = startApp();
    await setBudget(app, 100000);
    await spend(app, 85000);
    await setBudget(app, 200000);
    await spend(app, 5000);
    expect(notifications.shown, ['80']);

    await spend(app, 75000);

    expect(notifications.shown, ['80', '80']);
  });
}
