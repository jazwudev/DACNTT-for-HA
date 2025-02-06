import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:my_project/Api/UserService.dart';
import 'package:my_project/Admin/admin_panel.dart';
import 'package:my_project/Desktop/home_page_desktop.dart';
import 'package:my_project/Mobile_Screen/home_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class EmailLoginService {

  Future<void> saveFCMToken() async {
    try {
      FirebaseMessaging messaging = FirebaseMessaging.instance;
      String? token = await messaging.getToken();

<<<<<<< Updated upstream
<<<<<<< Updated upstream
      User? currentUser = FirebaseAuth.instance.currentUser;
      
      if (currentUser != null) {
        DatabaseReference userRef = FirebaseDatabase.instance.ref("users/${currentUser.uid}");

        await userRef.update({
          "fcmToken": token,
        });
        print("FCM Token saved: $token");
      }
        } catch (e) {
=======
=======
>>>>>>> Stashed changes
      if (token != null) {
        User? currentUser = FirebaseAuth.instance.currentUser;
        
        if (currentUser != null) {
          DatabaseReference userRef = FirebaseDatabase.instance.ref("users/${currentUser.uid}");

          await userRef.update({
            "fcmToken": token,
          });
          print("FCM Token saved: $token");
        }
      }
    } catch (e) {
<<<<<<< Updated upstream
>>>>>>> Stashed changes
=======
>>>>>>> Stashed changes
      print("Error saving FCM token: $e");
    }
  }

  Future<void> handleSignIn(BuildContext context, String email, String password) async {
    if (email.isEmpty || password.isEmpty) {
      _showDialog(context, 'Vui lòng nhập đầy đủ thông tin');
      return;
    }

    try {
      final response = await UserService().login(email, password);

      if (response['token'] != null) {
        final String token = response['token'];
        const FlutterSecureStorage secureStorage = FlutterSecureStorage();

        final String role = response['role'] ?? 'user'; 

        if (kIsWeb) {
          await secureStorage.write(key: 'isLoggedIn', value: 'true');
          await secureStorage.write(key: 'userId', value: response['uid']);
          await secureStorage.write(key: 'token', value: token);
          await secureStorage.write(key: 'role', value: role);
          await saveFCMToken();
          _navigateBasedOnRole(context, role);
        } else {
          SharedPreferences prefs = await SharedPreferences.getInstance();
          await prefs.setBool('isLoggedIn', true);
          await prefs.setString('userId', response['uid']);
          await prefs.setString('token', token);
          await prefs.setString('role', role);

          _navigateBasedOnRole(context, role);
        }
      } else {
        _showDialog(context, 'Đăng nhập thất bại: ${response['message'] ?? 'Unknown error'}');
      }
    } catch (error) {
      _showDialog(context, 'Đăng nhập thất bại: $error');
    }
  }

  void _navigateBasedOnRole(BuildContext context, String role) {
    try {
      Widget targetPage = _selectHomePageByPlatform();

      if (role == 'admin') {
        targetPage = const AdminPanel();
      }

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => targetPage),
      );
    } catch (e) {
      print('Lỗi chuyển trang: $e');
    }
  }

  Widget _selectHomePageByPlatform() {
    if (kIsWeb) {
      return const HomePageDesktop();
    } else {
      return const HomeScreen();
    }
  }

  void _showDialog(BuildContext context, String message) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Thông báo'),
          content: Text(message),
          actions: <Widget>[
            TextButton(
              child: const Text('Đóng'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }
}