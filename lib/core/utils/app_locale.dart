import 'dart:ui';

import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';

/// The only language of the app.
const appLocale = Locale('id');

/// Makes every `DateFormat` in the app use Indonesian names of days and months.
Future<void> useIndonesianLocale() async {
  await initializeDateFormatting(appLocale.languageCode);
  Intl.defaultLocale = appLocale.languageCode;
}
