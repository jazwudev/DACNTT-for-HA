import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:zap/Api/UserService.dart';
import 'package:zap/Admin/admin_panel.dart';
import 'package:zap/Desktop/home_page_desktop.dart';
import 'package:zap/Mobile_Screen/home_screen.dart';
import 'package:zap/NotificationService.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FacebookLoginService {
  final BuildContext context;
  final UserService _userService = UserService();
  final NotificationService _notificationService = NotificationService();
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();

  FacebookLoginService(this.context);

  Future<void> handleFacebookLogin() async {
    if (!context.mounted) return;
    _showLoadingDialog();
    
    try {
      final fcmToken = await _getDeviceToken();
      final LoginResult result = await FacebookAuth.instance.login(permissions: ['email', 'public_profile']);
      
      if (result.status == LoginStatus.success) {
        final userData = await FacebookAuth.instance.getUserData(fields: "id,name,email,picture.width(720)");
        await _processSuccessfulLogin(userData, fcmToken);
      } else {
        _showErrorSnackBar('Đăng nhập thất bại: ${result.message ?? ''}');
      }
    } catch (e) {
      _handleLoginError(e);
    } finally {
      _hideLoadingDialog();
    }
  }

  Future<void> _processSuccessfulLogin(Map<String, dynamic> userData, String fcmToken) async {
    try {
      final userInfo = await _userService.getUserProfile(userData['id']);
      final role = await _userService.getUserRole(userData['id']);
      
      await _userService.saveUserInfo(
        uid: userData['id'] ?? '',
        displayName: userData['name'] ?? userInfo['displayName'] ?? '',
        email: userData['email'] ?? userInfo['email'] ?? '',
        photoUrl: userData['picture']?['data']?['url'] ?? userInfo['photoUrl'] ?? '',
        userType: "FacebookUser",
        fcmToken: fcmToken,
        premium: userInfo['premium'] ?? false,
      );
      
      await _saveLoginCredentials(userData);
      _navigateBasedOnRole(role);
    } catch (e) {
      _handleLoginError(e);
    }
  }

  Future<String> _getDeviceToken() async {
    try {
      await _notificationService.requestNotificationPermission();
      _notificationService.isTokenRefresh();
      return await _notificationService.getDeviceToken() ?? '';
    } catch (error) {
      debugPrint("Lỗi khi lấy device token: $error");
      return '';
    }
  }

  void _navigateBasedOnRole(String role) {
    if (!context.mounted) return;

    Widget targetPage = (role == 'admin' && kIsWeb) ? const AdminPanel() : (kIsWeb ? const HomePageDesktop() : const HomeScreen());
    
    Navigator.of(context, rootNavigator: true).pushReplacement(
      MaterialPageRoute(builder: (context) => targetPage),
    );
  }

  Future<void> _saveLoginCredentials(Map<String, dynamic> userData) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final data = {'isLoggedIn': true, 'userData': jsonEncode(userData)};

      if (kIsWeb) {
        await Future.wait(data.entries.map((e) => _secureStorage.write(key: e.key, value: e.value.toString())));
      } else {
        await Future.wait(data.entries.map((e) => e.key == 'isLoggedIn' ? prefs.setBool(e.key, e.value as bool) : prefs.setString(e.key, e.value.toString())));
      }
    } catch (e) {
      debugPrint('Lỗi khi lưu thông tin đăng nhập: $e');
    }
  }

  void _showLoadingDialog() {
    if (context.mounted) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => const Center(child: CircularProgressIndicator()),
      );
    }
  }

  void _hideLoadingDialog() {
    if (context.mounted && Navigator.of(context, rootNavigator: true).canPop()) {
      Navigator.of(context, rootNavigator: true).pop();
    }
  }

  void _handleLoginError(dynamic error) {
    debugPrint('Facebook login error: $error');
    _showErrorSnackBar(_getErrorMessage(error));
  }

  void _showErrorSnackBar(String message) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
    }
  }

  String _getErrorMessage(dynamic error) {
    return switch (error) {
      TimeoutException _ => 'Hết thời gian kết nối. Vui lòng thử lại.',
      SocketException _ => 'Lỗi kết nối mạng. Vui lòng kiểm tra đường truyền.',
      FirebaseException _ => 'Lỗi xác thực Firebase: ${error.message}',
      String _ => error,
      _ => 'Đăng nhập thất bại. Vui lòng thử lại.',
    };
  }
}
