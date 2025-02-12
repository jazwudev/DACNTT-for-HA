import 'dart:async';
import 'dart:io';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:my_project/Api/UserService.dart';
import 'package:my_project/Admin/admin_panel.dart';
import 'package:my_project/Desktop/home_page_desktop.dart';
import 'package:my_project/Mobile_Screen/home_screen.dart';
import 'package:my_project/NotificationService.dart';
import 'package:shared_preferences/shared_preferences.dart';

class EmailLoginService {
  final NotificationService _notificationService = NotificationService();
  final UserService _userService = UserService();
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();
  
Future<void> handleSignIn(BuildContext context, String email, String password) async {
  final scaffoldMessenger = ScaffoldMessenger.of(context);
  final navigator = Navigator.of(context, rootNavigator: true);

  _showLoadingDialog(context);

    try {
      debugPrint("Bắt đầu lấy device token...");
      final fcmToken = await _getDeviceToken().timeout(const Duration(seconds: 5));
      debugPrint("Device token nhận được: $fcmToken");

      debugPrint("Bắt đầu đăng nhập...");
      final response = await _loginWithRetry(email, password, fcmToken);
      debugPrint("Phản hồi đăng nhập: $response");

      if (navigator.canPop()) navigator.pop();

      if (context.mounted) {
        await _handleLoginResponse(context, response);
      }

    } catch (error) {
      if (navigator.canPop()) navigator.pop();
      debugPrint("Lỗi khi đăng nhập: $error");

      if (context.mounted) {
        _showErrorDialog(context, error);
      }
    }
  }


  void _showLoadingDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(
        child: CircularProgressIndicator(),
      ),
    );
  }

  Future<String> _getDeviceToken() async {
    try {
      await _notificationService.requestNotificationPermission();
      final fcmToken = await _notificationService.getDeviceToken();
      _notificationService.isTokenRefresh();
      return fcmToken ?? '';
    } catch (error) {
      debugPrint("Lỗi khi lấy device token: $error");
      return '';
    }
  }

  Future<void> _handleLoginResponse(BuildContext context, Map<String, dynamic> response) async {
    final navigator = Navigator.of(context, rootNavigator: true);

    if (response['token'] != null) {
      await _saveLoginCredentials(response);

      if (context.mounted) {
        _navigateBasedOnRole(context, response['role'] ?? 'user');
      }
    } else {
      if (context.mounted) {
        _showErrorDialog(context, response['message'] ?? 'Đăng nhập thất bại');
      }
    }
  }

  Future<Map<String, dynamic>> _loginWithRetry(
    String email, 
    String password, 
    String fcmToken, 
    {int maxRetries = 3}
  ) async {
    for (int retry = 0; retry < maxRetries; retry++) {
      try {
        return await _userService
            .login(email, password, fcmToken)
            .timeout(const Duration(seconds: 10));
      } catch (e) {
        _handleLoginRetryError(e, retry, maxRetries);
      }
    }
    throw Exception('Đăng nhập thất bại sau nhiều lần thử');
  }

  void _handleLoginRetryError(dynamic e, int retry, int maxRetries) {
    debugPrint("Lỗi đăng nhập (thử ${retry + 1}): $e");
    if (e is TimeoutException && retry < maxRetries - 1) {
      Future.delayed(Duration(seconds: 2 * (retry + 1)));
    } else {
      throw e;
    }
  }

  Future<void> _saveLoginCredentials(Map<String, dynamic> response) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final data = {
        'isLoggedIn': 'true',
        'userId': response['uid'] ?? '',
        'token': response['token'],
        'role': response['role'] ?? 'user'
      };

      if (kIsWeb) {
        await Future.wait(data.entries.map((e) => 
          _secureStorage.write(key: e.key, value: e.value)
        ));
      } else {
        await Future.wait(data.entries.map((e) => 
          prefs.setString(e.key, e.value)
        ));
      }
    } catch (e) {
      debugPrint('Lỗi khi lưu thông tin đăng nhập: $e');
    }
  }

  void _navigateBasedOnRole(BuildContext context, String role) {
    final navigator = Navigator.of(context, rootNavigator: true);

    try {
      Widget targetPage;

      if (role == 'admin' && kIsWeb) {
        targetPage = const AdminPanel();
      } else {
        targetPage = kIsWeb ? const HomePageDesktop() : const HomeScreen();
      }

      navigator.pushReplacement(
        MaterialPageRoute(builder: (context) => targetPage),
      );
    } catch (e) {
      debugPrint('Lỗi chuyển trang: $e');
    }
  }

  void _showErrorDialog(BuildContext context, dynamic error) {
    final errorMessage = _getErrorMessage(error);
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Thông báo'),
        content: Text(errorMessage),
        actions: [
          TextButton(
            child: const Text('Đóng'),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }

  String _getErrorMessage(dynamic error) {
    if (error is TimeoutException) {
      return 'Hết thời gian kết nối. Vui lòng thử lại.';
    }
    if (error is SocketException) {
      return 'Lỗi kết nối mạng. Vui lòng kiểm tra đường truyền.';
    }
    if (error is FirebaseException) {
      return 'Lỗi xác thực Firebase: ${error.message}';
    }
    if (error is String) {
      return error;
    }
    return 'Đăng nhập thất bại. Vui lòng thử lại.';
  }
}
