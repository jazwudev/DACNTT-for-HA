// auth_service.dart
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:my_project/Api/UserService.dart';
import 'package:my_project/Desktop/home_page_desktop.dart';
import 'package:my_project/Mobile_Screen/home_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class EmailLoginService {
  Future<void> handleSignIn(BuildContext context, String email, String password) async {
    if (email.isEmpty || password.isEmpty) {
      _showDialog(context, 'Vui lòng nhập đầy đủ thông tin');
      return;
    }

    try {
      final response = await UserService().login(email, password);

      if (response['token'] != null) {
        final String token = response['token'];

        SharedPreferences prefs = await SharedPreferences.getInstance();
        await prefs.setBool('isLoggedIn', true);
        await prefs.setString('userId', response['uid']);
        await prefs.setString('token', token);
        if (kIsWeb) {
          Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const HomePageDesktop()),
        );
        } else {
          Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const HomeScreen()),
        );
        }
        
      } else {
        _showDialog(context, 'Đăng nhập thất bại: ${response['message'] ?? 'Unknown error'}');
      }
    } catch (error) {
      _showDialog(context, 'Đăng nhập thất bại: $error');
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