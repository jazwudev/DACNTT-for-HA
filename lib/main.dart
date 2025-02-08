import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'package:my_project/Api/ApiService.dart';
import 'package:my_project/Api/ChatService.dart';
import 'package:my_project/Api/ChatbotService.dart';
import 'package:my_project/Api/CourseService.dart';
import 'package:my_project/Api/ExerciseService.dart';
import 'package:my_project/Api/ForumService.dart';
import 'package:my_project/Api/LessonService.dart';
import 'package:my_project/Api/PaymentService.dart';
import 'package:my_project/Api/PersonalizedService.dart';
import 'package:my_project/Api/TestService.dart';
import 'package:my_project/Api/UserService.dart';
import 'package:my_project/Api/VideoService.dart';
import 'package:my_project/Api/VocabService.dart';
import 'package:my_project/Api/YoutubeService.dart';
import 'package:my_project/Desktop/home_page_desktop.dart';
import 'package:my_project/Desktop/OnboardingDesktop/onboarding_desktop.dart';
import 'package:my_project/Desktop/onboarding_desktop_small.dart';
import 'package:my_project/Mobile_Screen/home_screen.dart';
import 'package:my_project/Mobile_Screen/mobile_onboarding.dart';
import 'package:my_project/api/AdminService.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:firebase_messaging/firebase_messaging.dart';

void checkAPNSToken() async {
  String? apnsToken = await FirebaseMessaging.instance.getAPNSToken();
  print("APNs Token: $apnsToken");
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (kIsWeb) {
    await Firebase.initializeApp(
      options: const FirebaseOptions(
        apiKey: "AIzaSyAfVbWWeKM7gO4Wb3hsHP12RXnsGjNJJq8",
        authDomain: "finalsoa-fae05.firebaseapp.com",
        projectId: "finalsoa-fae05",
        storageBucket: "finalsoa-fae05.appspot.com",
        messagingSenderId: "79853946102",
        appId: "1:79853946102:web:f7ce38cd4a766bca43d8d7",
        measurementId: "G-5QF5YT3B3R",
      ),
    );
  } else {
    await Firebase.initializeApp();
  }

  await FirebaseAppCheck.instance.activate(
    webProvider: ReCaptchaV3Provider('your-recaptcha-site-key'),
    androidProvider: AndroidProvider.debug,
    appleProvider: AppleProvider.appAttest,
  );

  bool isLoggedIn = false;
  SharedPreferences prefs = await SharedPreferences.getInstance();
  const FlutterSecureStorage secureStorage = FlutterSecureStorage();

  if (kIsWeb) {
    try {
      isLoggedIn = await secureStorage.read(key: 'isLoggedIn') == 'true';
    } catch (e) {
      debugPrint("Error accessing secureStorage: $e");
    }
  } else {
    isLoggedIn = prefs.getBool('isLoggedIn') ?? false;
  }

  AdminService.initialize();
  ApiService.initialize();
  UserService.initialize();
  LessonService.initialize();
  ExerciseService.initialize();
  CourseService.initialize();
  VocabService.initialize();
  TestService.initialize();
  YoutubeService.initialize();
  ForumService.initialize();
  VideoService.initialize();
  ChatService.initialize();
  ChatbotService.initialize();
  PersonalizedService.initialize();
  PaymentService.initialize();

  if (kIsWeb) {
    await FacebookAuth.instance.webAndDesktopInitialize(
      appId: "1252053459184425",
      cookie: true,
      xfbml: true,
      version: "v18.0",
    );
  }

  runApp(MyApp(isLoggedIn: isLoggedIn));
}

class MyApp extends StatefulWidget {
  final bool isLoggedIn;

  const MyApp({super.key, required this.isLoggedIn});

  @override
  // ignore: library_private_types_in_public_api
  _MyAppState createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late bool isLoggedIn;

  @override
  void initState() {
    super.initState();
    isLoggedIn = widget.isLoggedIn;
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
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
      ),
      home: isLoggedIn
          ? (kIsWeb ? const HomePageDesktop() : const HomeScreen())
          : const MyHomePage(),
    );
  }
}

class MyHomePage extends StatelessWidget {
  const MyHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;

    if (screenWidth > 760) {
      return const OnboardingDesktop();
    } else if (screenWidth > 500) {
      return const OnboardingDesktopSmall();
    } else {
      return const MobileOnboarding();
    }
  }
}
