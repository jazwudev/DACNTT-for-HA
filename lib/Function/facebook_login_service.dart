// ignore_for_file: use_build_context_synchronously

import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';
import 'package:my_project/Api/UserService.dart';
import 'package:my_project/Desktop/home_page_desktop.dart';
import 'package:my_project/Mobile_Screen/home_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FacebookLoginService {
  final BuildContext context;

  FacebookLoginService(this.context);

  Future<void> handleFacebookLogin() async {
    try {
      final LoginResult result = await FacebookAuth.instance.login(
        permissions: ['email', 'public_profile'],
      );
      if (kDebugMode) {
        print('Facebook login result: $result');
      }

      if (result.status == LoginStatus.success) {
        // Get user data from Facebook
        final userData = await FacebookAuth.instance.getUserData(
          fields: "id,name,email,picture.width(720)",
        );
        if (kDebugMode) {
          print('Facebook user data: $userData');
        }

        // Save user info using your service
        await UserService().saveUserInfo(
          uid: userData['id'] ?? '', // Facebook ID as uid
          displayName: userData['name'] ?? '',
          email: userData['email'] ?? '',
          photoURL: userData['picture']?['data']?['url'],
          userType: "FacebookUser",
        );

        // Set login status
        SharedPreferences prefs = await SharedPreferences.getInstance();
        await prefs.setBool('isLoggedIn', true);
        // Optionally store the Facebook user ID
        await prefs.setString('userId', userData['id'] ?? '');
        String userInfoJson = jsonEncode({
          'displayName': userData['name'] ?? '',
          'email': userData['email'] ?? '',
          'photoURL': userData['picture']?['data']?['url'],
          'userType': "FacebookUser",
        });
        await prefs.setString('userInfo', userInfoJson);

        if (kIsWeb) {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (context) => const HomePageDesktop()),
          );
        } else if (Platform.isAndroid || Platform.isIOS) {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (context) => const HomeScreen()),
          );
        } else {
          // Default case, nếu cần
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (context) => const HomePageDesktop()),
          );
        }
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
}