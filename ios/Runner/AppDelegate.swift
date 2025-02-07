import UIKit
import Flutter
import Firebase
import FirebaseMessaging
import UserNotifications

@main
@objc class AppDelegate: FlutterAppDelegate, MessagingDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    // 1. Cấu hình Firebase
    FirebaseApp.configure()
    
    // 2. Đăng ký các plugin Flutter
    GeneratedPluginRegistrant.register(with: self)
    
    // 3. Yêu cầu nhận remote notifications
    application.registerForRemoteNotifications()
    
    // 4. Thiết lập UNUserNotificationCenter delegate (FlutterAppDelegate thường đã tuân thủ sẵn)
    UNUserNotificationCenter.current().delegate = self
    
    // 5. Yêu cầu quyền thông báo
    let authOptions: UNAuthorizationOptions = [.alert, .badge, .sound]
    UNUserNotificationCenter.current().requestAuthorization(options: authOptions) { granted, error in
      if let error = error {
        print("Lỗi khi yêu cầu quyền thông báo: \(error.localizedDescription)")
      } else {
        print("Quyền thông báo được cấp: \(granted)")
      }
    }
    
    // 6. Đặt delegate cho Firebase Messaging
    Messaging.messaging().delegate = self

    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
  
  // Hàm này sẽ được gọi khi đăng ký thông báo thành công
  override func application(_ application: UIApplication, didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data) {
    // Gán APNS token cho Firebase Messaging
    Messaging.messaging().apnsToken = deviceToken
    print("APNS token: \(deviceToken.map { String(format: "%02.2hhx", $0) }.joined())")
    super.application(application, didRegisterForRemoteNotificationsWithDeviceToken: deviceToken)
  }
  
  // Delegate của Firebase Messaging để nhận FCM token
  func messaging(_ messaging: Messaging, didReceiveRegistrationToken fcmToken: String?) {
    guard let token = fcmToken else {
      print("Không nhận được FCM Token")
      return
    }
    print("FCM Token: \(token)")
    // Gửi token lên server nếu cần
  }
}
