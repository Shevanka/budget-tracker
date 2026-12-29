import 'package:budget_tracker/features/notification_watcher/services/notification_listener_wrapper.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('decodes active notifications without haveExtraPicture', () {
    // The exact keys sent by the plugin's native getActiveNotificationData().
    final event = DefaultNotificationListenerWrapper.decodeActiveNotification({
      'id': 7,
      'packageName': 'com.bca',
      'title': 'BCA',
      'content': 'Pembayaran QRIS Rp 50.000',
      'onGoing': false,
      'postTime': 1793000000000,
    });

    expect(event.haveExtraPicture, isFalse);
    expect(event.packageName, 'com.bca');
    expect(event.content, 'Pembayaran QRIS Rp 50.000');
    expect(event.timestamp, 1793000000000);
  });
}
