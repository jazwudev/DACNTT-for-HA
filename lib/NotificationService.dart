import 'package:app_settings/app_settings.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

class NotificationService {
  FirebaseMessaging messaging = FirebaseMessaging.instance;

  Future<void> requestNotificationPermission() async {
    NotificationSettings settings = await messaging.requestPermission(
      alert: true,
      announcement: true,
      badge: true,
      carPlay: true,
      criticalAlert: true,
      provisional: true,
      sound: true
    );

    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      if (kDebugMode) {
        print("User granted permission");
      }
    } else if (settings.authorizationStatus == AuthorizationStatus.provisional) {
      if (kDebugMode) {
        print("User granted provisional permission");
      }
    } else {
      if (kIsWeb) {
        if (kDebugMode) {
          print("Notification permission denied on web");
        }
      } else if (defaultTargetPlatform == TargetPlatform.iOS) {
        AppSettings.openAppSettings(type: AppSettingsType.notification);
      } else if (defaultTargetPlatform == TargetPlatform.android) {
        AppSettings.openAppSettings(type: AppSettingsType.notification);
      } else {
        if (kDebugMode) {
          print("Unsupported platform for opening notification settings");
        }
      }
      if (kDebugMode) {
        print("User denied permission");
      }
    }
  }

  Future<String?> getDeviceToken() async {
    try {
      String? token = await messaging.getToken();
      return token;
    } catch (e) {
      if (kDebugMode) {
        print("Error getting device token: $e");
      }
      return null;
    }
  }

  void isTokenRefresh() async {
    try {
      messaging.onTokenRefresh.listen((event) {
        event.toString();
      });
    } catch (e) {
      if (kDebugMode) {
        print("Error getting device token: $e");
      }
      return null;
    }
  }

  void setupFirebaseMessaging() {
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      if (kDebugMode) {
        print("Foreground message: ${message.notification?.title}");
      }
    });

    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      if (kDebugMode) {
        print("Message opened app: ${message.notification?.title}");
      }
    });

    FirebaseMessaging.instance.getInitialMessage().then((RemoteMessage? message) {
      if (message != null) {
        if (kDebugMode) {
          print("App opened from terminated state: ${message.notification?.title}");
        }
      }
    });
  }
}
