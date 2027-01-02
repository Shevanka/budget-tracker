import 'package:budget_tracker/core/constants/default_categories.dart';
import 'package:budget_tracker/core/services/preferences_service.dart';
import 'package:budget_tracker/core/utils/year_month_utils.dart';
import 'package:budget_tracker/database/app_database.dart';
import 'package:budget_tracker/database/converters/transaction_type.dart';
import 'package:budget_tracker/database/database_provider.dart';
import 'package:budget_tracker/features/alerts/services/notification_service.dart';
import 'package:budget_tracker/features/budget/providers/budget_provider.dart';
import 'package:budget_tracker/features/notification_watcher/providers/notification_watcher_provider.dart';
import 'package:budget_tracker/features/notification_watcher/services/notification_listener_wrapper.dart';
import 'package:budget_tracker/features/smart_recording/models/receipt_scan_result.dart';
import 'package:budget_tracker/features/smart_recording/services/image_picker_wrapper.dart';
import 'package:budget_tracker/features/smart_recording/services/receipt_ocr_service.dart';
import 'package:drift/drift.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:notification_listener_service/notification_event.dart';

typedef _Entry = (int day, int hour, int amount, String category, String source, String note);

/// A made-up month of a student. None of this is real data.
const _thisMonth = <_Entry>[
  (1, 8, 2000000, DefaultCategories.allowanceId, 'BCA', 'Uang saku bulanan'),
  (1, 19, 27000, DefaultCategories.foodId, 'Tunai', 'Makan malam'),
  (2, 9, 650000, DefaultCategories.billsId, 'BCA', 'Kos bulan ini'),
  (3, 12, 18000, DefaultCategories.foodId, 'GoPay', 'Makan siang kantin'),
  (4, 17, 30000, DefaultCategories.transportId, 'Tunai', 'Bensin motor'),
  (5, 20, 54000, DefaultCategories.entertainmentId, 'ShopeePay', 'Langganan musik'),
  (6, 11, 86500, DefaultCategories.shoppingId, 'BCA', 'Sabun dan deterjen'),
  (7, 12, 22000, DefaultCategories.foodId, 'GoPay', 'Ayam geprek'),
  (8, 13, 15000, DefaultCategories.foodId, 'Tunai', 'Nasi pecel'),
  (9, 10, 450000, DefaultCategories.freelanceId, 'SeaBank', 'Desain poster acara'),
  (10, 19, 48000, DefaultCategories.foodId, 'GoPay', 'Makan bareng kelompok'),
  (11, 16, 75000, DefaultCategories.billsId, 'DANA', 'Paket data'),
  (12, 15, 42000, DefaultCategories.healthId, 'Tunai', 'Obat flu'),
  (13, 12, 20000, DefaultCategories.foodId, 'GoPay', 'Soto ayam'),
  (14, 17, 30000, DefaultCategories.transportId, 'Tunai', 'Bensin motor'),
  (15, 20, 63000, DefaultCategories.foodId, 'GoPay', 'Makan malam ulang tahun'),
  (16, 14, 129000, DefaultCategories.shoppingId, 'ShopeePay', 'Kabel data dan tas'),
  (17, 12, 19000, DefaultCategories.foodId, 'Tunai', 'Makan siang kantin'),
  (18, 9, 24000, DefaultCategories.transportId, 'GoPay', 'Ojek ke stasiun'),
  (19, 19, 45000, DefaultCategories.entertainmentId, 'BCA', 'Nonton bioskop'),
  (20, 8, 16000, DefaultCategories.foodId, 'Tunai', 'Sarapan bubur ayam'),
];

const _limits = {
  DefaultCategories.foodId: 300000,
  DefaultCategories.transportId: 150000,
  DefaultCategories.billsId: 750000,
  DefaultCategories.shoppingId: 200000,
  DefaultCategories.entertainmentId: 100000,
};

const _incomeCategories = {
  DefaultCategories.allowanceId,
  DefaultCategories.freelanceId,
};

Future<void> insertSampleData(ProviderContainer container) async {
  final now = DateTime.now();
  final dao = container.read(transactionDaoProvider);
  for (final (index, entry) in _thisMonth.indexed) {
    final (day, hour, amount, category, source, note) = entry;
    final date = DateTime(now.year, now.month, day, hour, 15);
    if (date.isAfter(now)) continue;
    await dao.insertTransaction(
      TransactionsCompanion.insert(
        id: 'sample-$index',
        amount: amount,
        type: _incomeCategories.contains(category)
            ? TransactionType.income
            : TransactionType.expense,
        categoryId: category,
        source: source,
        note: Value(note),
        date: date.toUtc(),
        createdAt: date.toUtc(),
      ),
    );
  }
  await container.read(budgetControllerProvider.notifier).saveBudget(
        yearMonth: YearMonthUtils.toYearMonth(now),
        totalLimit: 1600000,
        categoryLimits: _limits,
      );
}

/// Notifications waiting in the drawer when the app opens.
class SampleNotificationDrawer implements NotificationListenerWrapper {
  final _opened = DateTime.now();

  @override
  Future<bool> isPermissionGranted() async => true;

  @override
  Future<bool> requestPermission() async => true;

  @override
  Stream<ServiceNotificationEvent> get notificationsStream =>
      const Stream.empty();

  @override
  Future<List<ServiceNotificationEvent>> getActiveNotifications() async => [
        _event(
          1,
          'com.bca',
          'BCA',
          'Pembayaran QRIS sebesar Rp 32.000 ke KEDAI KOPI SENJA berhasil.',
        ),
        _event(
          2,
          'com.gojek.app',
          'GoPay',
          'Pembayaran Rp 21.500 ke MINIMARKET MAJU berhasil.',
        ),
      ];

  ServiceNotificationEvent _event(
    int id,
    String package,
    String title,
    String content,
  ) {
    return ServiceNotificationEvent(
      id: id,
      packageName: package,
      title: title,
      content: content,
      canReply: false,
      haveExtraPicture: false,
      hasRemoved: false,
      onGoing: false,
      timestamp: _opened
          .subtract(Duration(minutes: 20 * id))
          .millisecondsSinceEpoch,
      appIcon: null,
      extrasPicture: null,
      largeIcon: null,
    );
  }
}

class SampleReceiptPicker implements ImagePickerWrapper {
  @override
  Future<String?> pickImage({
    required ReceiptImageSource source,
    double? maxWidth,
    double? maxHeight,
    int? imageQuality,
  }) async =>
      'sample-receipt.jpg';
}

/// Stands in for ML Kit, which only runs on a phone. The text goes through the
/// real receipt parser.
class SampleReceiptReader implements ReceiptOcrService {
  @override
  Future<ReceiptScanResult> processImage(String imagePath) async {
    final now = DateTime.now();
    final day = now.day.toString().padLeft(2, '0');
    final month = now.month.toString().padLeft(2, '0');
    final lines = [
      'MINIMARKET MAJU',
      'JL. CONTOH NO. 1',
      '$day.$month.${now.year} 16:42',
      'MIE GORENG 5 3.100 15.500',
      'TELUR AYAM 1 14.000 14.000',
      'SUSU UHT 1L 1 18.900 18.900',
      'TOTAL 48.400',
      'TUNAI 50.000',
      'KEMBALI 1.600',
      'TERIMA KASIH',
    ];
    return ReceiptScanResult(
      imagePath: imagePath,
      rawText: lines.join('\n'),
      lines: lines,
      timestamp: now.toUtc(),
    );
  }

  @override
  Future<void> dispose() async {}
}

class SamplePreferences implements PreferencesService {
  final _values = <String, Object>{notificationWatcherEnabledPrefKey: true};

  @override
  bool getBool(String key, {bool defaultValue = false}) =>
      _values[key] as bool? ?? defaultValue;

  @override
  Future<bool> setBool(String key, bool value) async {
    _values[key] = value;
    return true;
  }

  @override
  List<String>? getStringList(String key) => _values[key] as List<String>?;

  @override
  Future<bool> setStringList(String key, List<String> value) async {
    _values[key] = value;
    return true;
  }

  @override
  int getInt(String key, {int defaultValue = 0}) =>
      _values[key] as int? ?? defaultValue;

  @override
  Future<bool> setInt(String key, int value) async {
    _values[key] = value;
    return true;
  }
}

/// Permission is granted, but nothing is shown.
class SilentNotifications extends LocalNotificationService {
  @override
  bool get isInitialized => false;

  @override
  Future<bool> initialize({
    DidReceiveNotificationResponseCallback? onDidReceiveNotificationResponse,
  }) async =>
      true;

  @override
  Future<bool> isPermissionGranted() async => true;

  @override
  Future<bool> requestPermission() async => true;

  @override
  Future<void> showReminder({
    required int id,
    required String title,
    required String body,
    String? payload,
  }) async {}
}
