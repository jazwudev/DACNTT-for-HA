import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';
import 'package:my_project/Api/UserService.dart';
import 'package:my_project/Admin/admin_panel.dart';
import 'package:my_project/Desktop/home_page_desktop.dart';
import 'package:my_project/Mobile_Screen/home_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FacebookLoginService {
  final BuildContext context;

  FacebookLoginService(this.context);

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

  Future<void> handleFacebookLogin() async {
    try {
      final LoginResult result = await FacebookAuth.instance.login(
        permissions: ['email', 'public_profile'],
      );
      if (kDebugMode) {
        print('Facebook login result: $result');
      }

      if (result.status == LoginStatus.success) {
        final userData = await FacebookAuth.instance.getUserData(
          fields: "id,name,email,picture.width(720)",
        );
        if (kDebugMode) {
          print('Facebook user data: $userData');
        }

        await UserService().saveUserInfo(
          uid: userData['id'] ?? '',
          displayName: userData['name'] ?? '',
          email: userData['email'] ?? '',
          photoUrl: userData['picture']?['data']?['url'],
          userType: "FacebookUser",
        );

        await saveFCMToken();
        final String role = await UserService().getUserRole(userData['id'] ?? '');

        SharedPreferences prefs = await SharedPreferences.getInstance();
        await prefs.setBool('isLoggedIn', true);
        await prefs.setString('userId', userData['id'] ?? '');
        await prefs.setString('role', role);


        _navigateBasedOnRole(role);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Đăng nhập thất bại: ${result.message}')),
        );
      }
    } catch (e) {
      if (kDebugMode) {
        print('Facebook login error: $e');
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Có lỗi xảy ra: $e')),
      );
    }
  }

  void _navigateBasedOnRole(String role) {
    try {
      Widget targetPage = _selectHomePageByPlatform();

      if (role == 'admin') {
        targetPage = const AdminPanel();
      }

      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (context) => targetPage),
      );
    } catch (e) {
      print('Lỗi chuyển trang: $e');
    }
  }

  Widget _selectHomePageByPlatform() {
    if (kIsWeb) {
      return const HomePageDesktop();
    } else if (Platform.isAndroid || Platform.isIOS) {
      return const HomeScreen();
    } else {
      return const HomePageDesktop();
    }
  }
}