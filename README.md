# Budget Tracker

An Android app for tracking spending in rupiah. It reads payment notifications from Indonesian banks and e-wallets, turns receipt photos into transactions, and warns you before a budget runs out. All data stays in a local database on the phone. The interface is in Indonesian.

<p>
  <img src="docs/images/dashboard.png" width="24%" alt="Dashboard with balance and budget progress">
  <img src="docs/images/review.png" width="24%" alt="Transactions detected from notifications">
  <img src="docs/images/receipt-review.png" width="24%" alt="Receipt turned into a transaction">
  <img src="docs/images/reports.png" width="24%" alt="Spending report by category">
</p>

The screenshots come from the real screens, filled with made-up sample data.

## Features

- **Automatic recording.** Detects payments and incoming money from 18 banks and e-wallets. Nothing is saved until you confirm it.
- **Receipt scan.** Reads the shop, date, items and total from a photo, on the device.
- **Budgets.** A monthly limit and a limit per category, with a notification at 80% and at 100%.
- **Daily reminder.** Only appears when nothing was recorded that day. You choose the time.
- **Reports.** Spending per category and per day, for a month, a week or any date range.
- **Categories.** Add your own with an icon and a color.

## Run it

You need the Flutter SDK (Dart 3.11 or newer; tested with Flutter 3.47.9), the Android SDK and a phone or emulator with Android 7.0 or newer.

```bash
git clone https://github.com/Shevanka/budget-tracker.git
cd budget-tracker
flutter pub get
flutter run
```

To build an installable file, run `flutter build apk --release`. Signing and the Play Store are covered in [docs/rilis.md](docs/rilis.md).

## Check your changes

```bash
flutter analyze
flutter test
```

After changing a table or a DAO, regenerate the database code:

```bash
dart run build_runner build --delete-conflicting-outputs
```

To render the screenshots again:

```bash
flutter test tool/screenshots/screenshots_test.dart
```

## How it is built

| Part | Choice |
| --- | --- |
| UI and state | Flutter, Riverpod, GoRouter |
| Storage | Drift (SQLite), shared_preferences |
| Charts | fl_chart |
| Receipt text | Google ML Kit, on the device |
| Notifications | flutter_local_notifications, notification_listener_service |

[PROJECT_CONTEXT.md](PROJECT_CONTEXT.md) describes the structure and the rules the code relies on.

## Documentation

The guides are in Indonesian.

- [User guide](docs/panduan-pengguna.md)
- [Testing guide](docs/uji-coba.md)
- [Release guide](docs/rilis.md)
- [Privacy policy draft](docs/kebijakan-privasi.md)
- [Audit report](docs/audit-2027-01.md)
- [Promo video and screenshots](docs/promosi/README.md)

## License

[MIT](LICENSE)
