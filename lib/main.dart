import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:provider/provider.dart';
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
import 'package:zap/Api/YoutubeService.dart';
import 'package:zap/Desktop/home_page_desktop.dart';
import 'package:zap/Desktop/OnboardingDesktop/onboarding_desktop.dart';
import 'package:zap/Function/UserHelper.dart';
import 'package:zap/Mobile_Screen/home_screen.dart';
import 'package:zap/NotificationService.dart';
import 'package:zap/Api/AdminService.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'ThemeProvider.dart';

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
    final services = [
      AdminService.initialize,
      UserService.initialize,
      LessonService.initialize,
      ExerciseService.initialize,
      CourseService.initialize,
      VocabService.initialize,
      TestService.initialize,
      YoutubeService.initialize,
      ForumService.initialize,
      VideoService.initialize,
      ChatService.initialize,
      ChatbotService.initialize,
      PersonalizedService.initialize,
      PaymentService.initialize,
    ];

    for (var service in services) {
      service();
    }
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

  Map<String, dynamic>? _userData;
  final UserDataService _userDataService = UserDataService();
  Future<void> loadUserData() async {
    _userData = await _userDataService.loadUserData();
  }

class UserRoleCheck {
  static Future<String> checkUserRole() async {
    try {
      return _userData!['role'];
    } catch (e) {
      debugPrint("Error checking User Role: $e");
      return "user";
    }
  }
}

Future<void> setupFirebaseAppCheck() async {
  try {
    await FirebaseAppCheck.instance.activate(
      webProvider: ReCaptchaV3Provider('6LdW_NYqAAAAABEoJXb9Jw8ZMECw46mVM_SUesKe'),
      androidProvider: AndroidProvider.debug,
      appleProvider: AppleProvider.appAttest,
    );
    debugPrint("✅ Firebase AppCheck đã được kích hoạt.");
  } catch (e) {
    debugPrint("❌ Lỗi khi kích hoạt Firebase AppCheck: $e");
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

  await Firebase.initializeApp(
    options: kIsWeb ? AppConfig.firebaseWebOptions : null,
  );

  final isLoggedIn = await LoginStatusChecker.checkLoginStatus();
  final userRole = await UserRoleCheck.checkUserRole();

  await ServiceInitializer.initializeServices();
  await setupFirebaseAppCheck();
  await setupFirebaseMessaging();

  NotificationService().requestNotificationPermission();

  if (kIsWeb) {
    await FacebookAuth.instance.webAndDesktopInitialize(
      appId: AppConfig.facebookWebConfig['appId']!,
      cookie: true,
      xfbml: true,
      version: AppConfig.facebookWebConfig['version']!,
    );
  }

  runApp(
    ChangeNotifierProvider(
      create: (context) => ThemeProvider(),
      child: MyApp(isLoggedIn: isLoggedIn, userRole: userRole),
    ),
  );
}

class MyApp extends StatelessWidget {
  final bool isLoggedIn;
  final String userRole;

  const MyApp({super.key, required this.isLoggedIn, required this.userRole});

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: _buildLightTheme(),
      darkTheme: _buildDarkTheme(),
      themeMode: themeProvider.isDarkMode ? ThemeMode.dark : ThemeMode.light,
      home: isLoggedIn
          ? (userRole == "admin" ? const AdminPanel() : (kIsWeb ? const HomePageDesktop() : const HomeScreen()))
          : const MyHomePage(),
    );
  }

  ThemeData _buildLightTheme() {
    return ThemeData(brightness: Brightness.light, fontFamily: 'Poppins', textTheme: _textTheme());
  }

  ThemeData _buildDarkTheme() {
    return ThemeData(brightness: Brightness.dark, fontFamily: 'Poppins', textTheme: _textTheme());
  }

  TextTheme _textTheme() {
    return const TextTheme(
      displayLarge: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
      displayMedium: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
      displaySmall: TextStyle(fontSize: 24),
      headlineMedium: TextStyle(fontSize: 20),
      headlineSmall: TextStyle(fontSize: 18),
      titleLarge: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
      bodyLarge: TextStyle(fontSize: 16),
      bodyMedium: TextStyle(fontSize: 14),
      titleMedium: TextStyle(fontSize: 16),
      titleSmall: TextStyle(fontSize: 14),
      labelLarge: TextStyle(fontSize: 14),
      bodySmall: TextStyle(fontSize: 12),
      labelSmall: TextStyle(fontSize: 10),
    );
  }
}


class MyHomePage extends StatelessWidget {
  const MyHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return const OnboardingDesktop();
  }
}
