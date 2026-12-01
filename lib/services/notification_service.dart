
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

import 'device_token_service.dart';

class NotificationService {
  static final FirebaseMessaging _messaging =
      FirebaseMessaging.instance;

  static Future<String?> getDeviceToken() async {
    return await _messaging.getToken();
  }

  static Future<void> initialize() async {
    // Meminta izin notifikasi
    final settings = await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    debugPrint(
      'Notification permission: ${settings.authorizationStatus}',
    );

    // Mendapatkan FCM Token
    final token = await getDeviceToken();

    debugPrint('====================================');
    debugPrint('FCM DEVICE TOKEN:');
    debugPrint(token ?? 'Token belum tersedia');
    debugPrint('====================================');

    // Memantau perubahan token Firebase
    _messaging.onTokenRefresh.listen((newToken) async {
      debugPrint('FCM TOKEN BARU: $newToken');

      try {
        await DeviceTokenService.registerToken(newToken);
        debugPrint('FCM Token baru berhasil dikirim ke backend.');
      } catch (e) {
        debugPrint('Gagal mengirim FCM Token baru: $e');
      }
    });

    // Menerima notifikasi saat aplikasi terbuka
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      debugPrint('NOTIFIKASI DITERIMA');
      debugPrint('Judul: ${message.notification?.title}');
      debugPrint('Pesan: ${message.notification?.body}');
    });

    // Ketika pengguna mengetuk notifikasi
    FirebaseMessaging.onMessageOpenedApp.listen(
      (RemoteMessage message) {
        debugPrint('NOTIFIKASI DIBUKA');
        debugPrint('Data: ${message.data}');
      },
    );
  }
}
