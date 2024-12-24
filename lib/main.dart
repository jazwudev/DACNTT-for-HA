import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:my_project/Api/ApiService.dart';
import 'package:my_project/Desktop/onboarding_desktop.dart';
import 'package:my_project/Desktop/onboarding_desktop_small.dart';
import 'package:my_project/Mobile_Screen/home_screen.dart';
import 'package:my_project/Mobile_Screen/mobile_onboarding.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';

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
          measurementId: "G-5QF5YT3B3R"),
    );
  } else {
    await Firebase.initializeApp();
  }

  SharedPreferences prefs = await SharedPreferences.getInstance();
  bool isLoggedIn = prefs.getBool('isLoggedIn') ?? false;
  ApiService.initialize();
  runApp(MyApp(isLoggedIn: isLoggedIn));
}

class MyApp extends StatefulWidget {
  final bool isLoggedIn;

  const MyApp({super.key, required this.isLoggedIn});

  @override
  _MyAppState createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late bool isLoggedIn;

  @override
  void initState() {
    super.initState();
    isLoggedIn = widget.isLoggedIn;
    // checkPermissions();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: isLoggedIn ? const HomeScreen() : const MyHomePage(),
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

// Future<void> checkPermissions() async {
//   // Kiểm tra quyền truy cập camera
//   // if (await Permission.camera.request().isGranted) {
//   //   print("Camera permission granted");
//   // } else {
//   //   print("Camera permission denied");
//   //   if (await Permission.camera.isPermanentlyDenied) {
//   //     openAppSettings();
//   //   }
//   // }

//   // Kiểm tra quyền truy cập ảnh
//   if (await Permission.photos.request().isGranted) {
//     print("Photos permission granted");
//   } else {
//     print("Photos permission denied");
//   }

//   // Kiểm tra quyền truy cập file
//   if (await Permission.storage.request().isGranted) {
//     print("Storage permission granted");
//   } else {
//     print("Storage permission denied");
//     if (await Permission.storage.isPermanentlyDenied) {
//       openAppSettings();
//     }
//   }
// }
