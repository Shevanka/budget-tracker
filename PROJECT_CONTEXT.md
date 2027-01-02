# Project context

Budget Tracker is an offline Android app. There is no server and no account.

## Structure

```text
lib/
├── main.dart         # Starts the app, opens the screen of a tapped notification
├── app.dart          # Theme, locale, notification and reminder listeners
├── core/             # Theme, formatting, calendar, default categories, settings
├── database/         # Drift tables, DAOs and migrations
├── routing/          # GoRouter paths and notification payloads
└── features/
    ├── alerts/                 # Budget alerts and local notifications
    ├── budget/                 # Monthly budget and category limits
    ├── categories/
    ├── dashboard/
    ├── notification_watcher/   # Bank and e-wallet notifications
    ├── reports/
    ├── settings/
    ├── smart_recording/        # Receipts, review screen, daily reminder
    └── transactions/
test/                 # Mirrors lib/, plus test/layout for small phones
tool/screenshots/     # Renders the real screens to docs/images
```

## From a notification to a transaction

1. `NotificationListenerWrapper` receives a notification from a watched app.
2. `NotificationParser.isPayment` drops chats, OTPs and promotions. They are never stored.
3. `NotificationLogService` stores the text once. The ID is derived from the app, text and time, so a repeated notification is ignored.
4. The review screen shows it as a draft.
5. Confirming creates the transaction and links it to the notification. Deleting the transaction brings the draft back.
6. The text of handled notifications is erased after 30 days. The row stays, so the same notification cannot return.

## Rules the code relies on

- Amounts are whole rupiah in an `int`. Never use `double` for money.
- Dates are stored in UTC. Months, weeks and days always follow the phone's own calendar. Use `YearMonthUtils` and `DateRangeFilter` for boundaries.
- Budget alerts fire once per limit and month. Keys are kept in the preferences and released again when spending drops below the limit.
- Reminders are scheduled 14 days ahead with Android alarms and renewed each time the app opens.
- Schema changes need a new `schemaVersion` and a step in `AppDatabase.migration`, with a test like `test/database/category_names_migration_test.dart`.
- Interface text is Indonesian. Code, comments and commits are in English.

## Platform

- Application ID: `com.pongo.budgettracker.budget_tracker`. It cannot change after the first Play Store release.
- Android 7.0 (API 24) or newer, Java and Kotlin 17.
- Release signing reads `android/key.properties`, which is not in the repository.
