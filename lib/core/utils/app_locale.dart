import 'dart:ui';

import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';

/// The app is written in Indonesian, whatever the phone language is.
abstract final class AppLocale {
  static const Locale locale = Locale('id');

  /// Loads Indonesian day and month names. Call before formatting any date.
  static Future<void> initialize() async {
    await initializeDateFormatting('id');
    Intl.defaultLocale = 'id';
  }
}
