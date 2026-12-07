import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import 'supabase_service.dart';

/// FCM push notifications: request permission, register the device token
/// (saved to profiles.fcm_token), and show foreground notifications.
/// All calls are guarded so the app never crashes if Firebase/APNs is absent.
class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  final _local = FlutterLocalNotificationsPlugin();
  bool _ready = false;

  /// Call after sign-in (we have a user to attach the token to).
  Future<void> init() async {
    try {
      final messaging = FirebaseMessaging.instance;
      await messaging.requestPermission();

      // Local notifications (foreground display).
      if (!_ready) {
        const init = InitializationSettings(
          android: AndroidInitializationSettings('@mipmap/ic_launcher'),
          iOS: DarwinInitializationSettings(),
        );
        await _local.initialize(init);
        _ready = true;
      }

      await _registerToken(await messaging.getToken());
      messaging.onTokenRefresh.listen(_registerToken);

      FirebaseMessaging.onMessage.listen(_showForeground);
    } catch (e) {
      debugPrint('NotificationService.init skipped: $e');
    }
  }

  Future<void> _registerToken(String? token) async {
    if (token == null) return;
    try {
      await SupabaseService.instance.saveFcmToken(token);
    } catch (e) {
      debugPrint('saveFcmToken failed: $e');
    }
  }

  void _showForeground(RemoteMessage msg) {
    final n = msg.notification;
    if (n == null) return;
    _local.show(
      n.hashCode,
      n.title,
      n.body,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'daweideli_default',
          'DaweiDeli',
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(),
      ),
    );
  }
}
