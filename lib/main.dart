import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zap/Admin/admin_panel.dart';
import 'package:zap/Api/ChatService.dart';
import 'package:zap/Api/ChatbotService.dart';
import 'package:zap/Api/CourseService.dart';
import 'package:zap/Api/ExerciseService.dart';
import 'package:zap/Api/ForumService.dart';
import 'package:zap/Api/LessonService.dart';
import 'package:zap/Api/PaymentService.dart';
import 'package:zap/Api/PersonalizedService.dart';
import 'package:zap/Api/TestService.dart';
import 'package:zap/Api/UserService.dart';
import 'package:zap/Api/VideoService.dart';
import 'package:zap/Api/VocabService.dart';
import 'package:zap/Desktop/home_page_desktop.dart';
import 'package:zap/Desktop/OnboardingDesktop/onboarding_desktop.dart';
import 'package:zap/Desktop/onboarding_desktop_small.dart';
import 'package:zap/Function/UserHelper.dart';
import 'package:zap/Mobile_Screen/home_screen.dart';
import 'package:zap/Mobile_Screen/mobile_onboarding.dart';
import 'package:zap/NotificationService.dart';
import 'package:zap/Api/AdminService.dart';

class AppConfig {
  static const firebaseWebOptions = FirebaseOptions(
    apiKey: "AIzaSyAfVbWWeKM7gO4Wb3hsHP12RXnsGjNJJq8",
    authDomain: "finalsoa-fae05.firebaseapp.com",
    projectId: "finalsoa-fae05",
    storageBucket: "finalsoa-fae05.appspot.com",
    messagingSenderId: "79853946102",
    appId: "1:79853946102:web:f7ce38cd4a766bca43d8d7",
    measurementId: "G-5QF5YT3B3R",
    databaseURL:
        "https://finalsoa-fae05-default-rtdb.asia-southeast1.firebasedatabase.app/",
  );

  static const facebookWebConfig = {
    'appId': "1252053459184425",
    'version': "v18.0",
  };
}

class ServiceInitializer {
  static Future<void> initializeServices() async {
    await Future.wait([
      AdminService.initialize(),
      UserService.initialize(),
      LessonService.initialize(),
      ExerciseService.initialize(),
      CourseService.initialize(),
      VocabService.initialize(),
      TestService.initialize(),
      ForumService.initialize(),
      VideoService.initialize(),
      ChatService.initialize(),
      ChatbotService.initialize(),
      PersonalizedService.initialize(),
      PaymentService.initialize(),
    ]);
  }
}

class LoginStatusChecker {
  static const FlutterSecureStorage _storage = FlutterSecureStorage();

  static Future<bool> checkLoginStatus() async {
    try {
      if (kIsWeb) {
        return await _checkWebLoginStatus();
      } else {
        return await _checkMobileLoginStatus();
      }
    } catch (e) {
      debugPrint("Error checking login status: $e");
      return false;
    }
  }

  static Future<bool> _checkWebLoginStatus() async {
    final storedLoginStatus = await _storage.read(key: 'isLoggedIn');
    return storedLoginStatus?.toLowerCase() == 'true';
  }

  static Future<bool> _checkMobileLoginStatus() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('isLoggedIn') ?? false;
  }
}

class UserRoleCheck {
  static final UserDataService _userDataService = UserDataService();
  static Map<String, dynamic>? _userData;
  static Completer<void>? _loadingCompleter;

  static Future<void> loadUserData() async {
    if (_userData != null) return;

    if (_loadingCompleter == null || _loadingCompleter!.isCompleted) {
      _loadingCompleter = Completer<void>();
      try {
        _userData = await _userDataService.loadUserData();
        _loadingCompleter!.complete();
      } catch (e) {
        _loadingCompleter!.completeError(e);
        debugPrint("Error loading user data: $e");
      }
    }

    return _loadingCompleter!.future;
  }

  static Future<String> checkUserRole() async {
    try {
      await loadUserData();
      return _userData?['role'] ?? "user";
    } catch (e) {
      debugPrint("Error checking User Role: $e");
      return "user";
    }
  }
}

Future<void> setupFirebaseMessaging() async {
  if (kIsWeb) {
    await FirebaseMessaging.instance.getToken();
  } else {
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      debugPrint("Received a message: ${message.notification?.title}");
    });
  }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    // Khởi tạo Firebase
    if (kIsWeb) {
      await Firebase.initializeApp(options: AppConfig.firebaseWebOptions);
    } else {
      await Firebase.initializeApp();
    }

    // Khởi tạo các dịch vụ
    await ServiceInitializer.initializeServices();

    // Thiết lập Firebase Messaging
    await setupFirebaseMessaging();

    // Kiểm tra trạng thái đăng nhập và vai trò người dùng
    final isLoggedIn = await LoginStatusChecker.checkLoginStatus();
    await UserRoleCheck.loadUserData();
    final userRole = await UserRoleCheck.checkUserRole();

    // Khởi tạo Facebook Auth (nếu là web)
    if (kIsWeb) {
      await FacebookAuth.instance.webAndDesktopInitialize(
        appId: AppConfig.facebookWebConfig['appId']!,
        cookie: true,
        xfbml: true,
        version: AppConfig.facebookWebConfig['version']!,
      );
    }

    // Yêu cầu quyền thông báo
    NotificationService().requestNotificationPermission();

    // Chạy ứng dụng
    runApp(MyApp(isLoggedIn: isLoggedIn, userRole: userRole));
  } catch (e) {
    debugPrint("Error during initialization: $e");
  }
}

class MyApp extends StatelessWidget {
  final bool isLoggedIn;
  final String userRole;

  const MyApp({super.key, required this.isLoggedIn, required this.userRole});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: _buildAppTheme(),
      home: isLoggedIn
          ? (kIsWeb
              ? (userRole == "admin" ? const AdminPanel() : const HomePageDesktop())
              : const HomeScreen())
          : const MyHomePage(),
    );
  }

  ThemeData _buildAppTheme() {
    return ThemeData(
      fontFamily: 'Poppins',
      textTheme: const TextTheme(
        displayLarge: TextStyle(
            fontFamily: 'Poppins', fontSize: 32, fontWeight: FontWeight.bold),
        displayMedium: TextStyle(
            fontFamily: 'Poppins', fontSize: 28, fontWeight: FontWeight.bold),
        displaySmall: TextStyle(fontFamily: 'Poppins', fontSize: 24),
        headlineMedium: TextStyle(fontFamily: 'Poppins', fontSize: 20),
        headlineSmall: TextStyle(fontFamily: 'Poppins', fontSize: 18),
        titleLarge: TextStyle(
            fontFamily: 'Poppins', fontSize: 16, fontWeight: FontWeight.bold),
        bodyLarge: TextStyle(fontFamily: 'Poppins', fontSize: 16),
        bodyMedium: TextStyle(fontFamily: 'Poppins', fontSize: 14),
        titleMedium: TextStyle(fontFamily: 'Poppins', fontSize: 16),
        titleSmall: TextStyle(fontFamily: 'Poppins', fontSize: 14),
        labelLarge: TextStyle(fontFamily: 'Poppins', fontSize: 14),
        bodySmall: TextStyle(fontFamily: 'Poppins', fontSize: 12),
        labelSmall: TextStyle(fontFamily: 'Poppins', fontSize: 10),
      ),
    );
  }
}

class MyHomePage extends StatelessWidget {
  const MyHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    if (screenWidth > 760) {
      return const OnboardingDesktop();
    } else if (screenWidth > 500) {
      return const OnboardingDesktopSmall();
    } else {
      return const MobileOnboarding();
    }
  }
}