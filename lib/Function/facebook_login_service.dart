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
        // Lấy thông tin người dùng từ Facebook
        final userData = await FacebookAuth.instance.getUserData(
          fields: "id,name,email,picture.width(720)",
        );
        if (kDebugMode) {
          print('Facebook user data: $userData');
        }

        // Lưu thông tin người dùng vào backend hoặc local storage
        await UserService().saveUserInfo(
          uid: userData['id'] ?? '',
          displayName: userData['name'] ?? '',
          email: userData['email'] ?? '',
          photoURL: userData['picture']?['data']?['url'],
          userType: "FacebookUser",
        );

        // Thiết lập trạng thái đăng nhập trong SharedPreferences
        SharedPreferences prefs = await SharedPreferences.getInstance();
        await prefs.setBool('isLoggedIn', true); // Set isLoggedIn thành true
        await prefs.setString('userId', userData['id'] ?? '');

        // Điều hướng đến màn hình phù hợp
        if (kIsWeb) {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (context) => const HomePageDesktop()),
          );
        } else if (Platform.isAndroid || Platform.isIOS) {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (context) => const HomeScreen()),
          );
        } else {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (context) => const HomePageDesktop()),
          );
        }
      } else {
        // Hiển thị thông báo nếu đăng nhập thất bại
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Đăng nhập thất bại: ${result.message}')),
        );
      }
    } catch (e) {
      // Xử lý lỗi và hiển thị thông báo
      if (kDebugMode) {
        print('Facebook login error: $e');
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Có lỗi xảy ra: $e')),
      );
    }
  }
}
