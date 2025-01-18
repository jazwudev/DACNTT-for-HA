import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:my_project/Api/UserService.dart';
import 'package:my_project/Admin/admin_panel.dart'; // Thêm import AdminPanel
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
        const FlutterSecureStorage secureStorage = FlutterSecureStorage();

        // Lấy thông tin role từ phản hồi
        final String role = response['role'] ?? 'user'; // Giả sử role được trả về từ API

        if (kIsWeb) {
          await secureStorage.write(key: 'isLoggedIn', value: 'true');
          await secureStorage.write(key: 'userId', value: response['uid']);
          await secureStorage.write(key: 'token', value: token);
          await secureStorage.write(key: 'role', value: role); // Lưu role

          // Kiểm tra role và điều hướng
          if (role == 'admin') {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => const AdminPanel()),
            );
          } else {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => const HomePageDesktop()),
            );
          }
        } else {
          // Lưu trữ vào SharedPreferences nếu không phải web
          SharedPreferences prefs = await SharedPreferences.getInstance();
          await prefs.setBool('isLoggedIn', true);
          await prefs.setString('userId', response['uid']);
          await prefs.setString('token', token);
          await prefs.setString('role', role); // Lưu role

          // Kiểm tra role và điều hướng
          if (role == 'admin') {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => const AdminPanel()),
            );
          } else {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => const HomeScreen()),
            );
          }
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