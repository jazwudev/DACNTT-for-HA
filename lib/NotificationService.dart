
import 'package:app_settings/app_settings.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:universal_io/io.dart';

class NotificationService {
  FirebaseMessaging messaging = FirebaseMessaging.instance;

  Future<void> requestNotificationPermission() async {
    if (Platform.isIOS) {
      if (kDebugMode) {
        print("🔕 Skipping notification permission request on iOS.");
      }
      return;
    }

    NotificationSettings settings = await messaging.requestPermission(
      alert: true,
      announcement: true,
      badge: true,
      carPlay: true,
      criticalAlert: true,
      provisional: true,
      sound: true,
    );

    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      if (kDebugMode) {
        print("✅ User granted permission.");
      }
    } else if (settings.authorizationStatus == AuthorizationStatus.provisional) {
      if (kDebugMode) {
        print("⚠️ User granted provisional permission.");
      }
    } else {
      if (kIsWeb) {
        if (kDebugMode) {
          print("❌ Notification permission denied on web.");
        }
      } else {
        AppSettings.openAppSettings(type: AppSettingsType.notification);
      }
      if (kDebugMode) {
        print("🚫 User denied permission.");
      }
    }
  }

  Future<void> disableFirebaseNotifications() async {
    await messaging.deleteToken();
    await messaging.unsubscribeFromTopic("*");
    if (kDebugMode) {
      print("🔕 Push notifications disabled.");
    }
  }

  Future<String?> getDeviceToken() async {
    try {
      String? token = await messaging.getToken();
      if (kDebugMode) {
        print("📲 Device token: $token");
      }
      return token;
    } catch (e) {
      if (kDebugMode) {
        print("❌ Error getting device token: $e");
      }
      return null;
    }
  }

  void isTokenRefresh() {
    messaging.onTokenRefresh.listen((token) {
      if (kDebugMode) {
        print("🔄 Token refreshed: $token");
      }
    }, onError: (e) {
      if (kDebugMode) {
        print("❌ Error on token refresh: $e");
      }
    });
  }

  void setupFirebaseMessaging() {
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      if (kDebugMode) {
        print("📩 Foreground message: ${message.notification?.title}");
      }
    });

    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      if (kDebugMode) {
        print("📬 Message opened app: ${message.notification?.title}");
      }
    });

    FirebaseMessaging.instance.getInitialMessage().then((RemoteMessage? message) {
      if (message != null) {
        if (kDebugMode) {
          print("🚀 App opened from terminated state: ${message.notification?.title}");
        }
      }
    });
  }
}
