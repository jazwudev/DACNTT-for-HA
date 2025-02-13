import 'dart:async';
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

  FacebookLoginService(this.context);

  Future<void> handleFacebookLogin() async {
    try {
      if (context.mounted) {
        _showLoadingDialog();
      }

      final fcmToken =
          await _getDeviceToken().timeout(const Duration(seconds: 5));
      final LoginResult result = await _performFacebookLogin();

      if (result.status == LoginStatus.success) {
        await _processSuccessfulLogin(result, fcmToken);
      } else {
        _handleLoginFailure(result.message);
      }
    } catch (e) {
      _handleLoginError(e);
    } finally {
      if (context.mounted) {
        _hideLoadingDialog();
      }
    }
  }

  Future<LoginResult> _performFacebookLogin() async {
    return await FacebookAuth.instance.login(
      permissions: ['email', 'public_profile'],
    );
  }

  Future<void> _processSuccessfulLogin(
      LoginResult result, String fcmToken) async {
    try {
      final userData = await _getUserDataFromFacebook();
      await _saveLoginCredentials(userData);
      await _saveUserInformation(userData, fcmToken);

      final role = await _userService.getUserRole(userData['id'] ?? '');

      if (context.mounted) {
        _navigateBasedOnRole(context, role);
      }
    } catch (e) {
      _handleLoginError(e);
    }
  }

  Future<Map<String, dynamic>> _getUserDataFromFacebook() async {
    return await FacebookAuth.instance.getUserData(
      fields: "id,name,email,picture.width(720)",
    );
  }

  Future<void> _saveUserInformation(
      Map<String, dynamic> userData, String fcmToken) async {
    await _userService.saveUserInfo(
        uid: userData['id'] ?? '',
        displayName: userData['name'] ?? '',
        email: userData['email'] ?? '',
        photoUrl: userData['picture']?['data']?['url'],
        userType: "FacebookUser",
        fcmToken: fcmToken);
  }

  void _navigateBasedOnRole(BuildContext context, String role) {
    if (!context.mounted) return;

    try {
      Widget targetPage;

      if (role == 'admin' && kIsWeb) {
        targetPage = const AdminPanel();
      } else {
        targetPage = kIsWeb ? const HomePageDesktop() : const HomeScreen();
      }

      Navigator.of(context, rootNavigator: true).pushReplacement(
        MaterialPageRoute(builder: (context) => targetPage),
      );
    } catch (e) {
      debugPrint('Lỗi chuyển trang: $e');
    }
  }

  Future<void> _saveLoginCredentials(Map<String, dynamic> response) async {
    final data = {
      'isLoggedIn': true,
      'userId': response['id'] ?? '',
      'token': response['token'],
      'role': response['role'] ?? 'user'
    };

    try {
      kIsWeb
          ? await _saveCredentialsForWeb(
              data.map((key, value) => MapEntry(key, value.toString())))
          : await _saveCredentialsForMobile(data.map((key, value) {
              if (key == 'isLoggedIn') {
                return MapEntry(key, value);
              }
              return MapEntry(key, value.toString());
            }));
    } catch (e) {
      debugPrint('Lỗi khi lưu thông tin đăng nhập: $e');
    }
  }

  Future<void> _saveCredentialsForWeb(Map<String, String> data) async {
    await Future.wait(data.entries
        .map((e) => _secureStorage.write(key: e.key, value: e.value)));
  }

  Future<void> _saveCredentialsForMobile(Map<String, String> data) async {
    final prefs = await SharedPreferences.getInstance();
    await Future.wait(data.entries.map((e) => prefs.setString(e.key, e.value)));
  }

  void _showLoadingDialog() {
    if (context.mounted) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => const Center(
          child: CircularProgressIndicator(),
        ),
      );
    }
  }

  void _hideLoadingDialog() {
    if (context.mounted &&
        Navigator.of(context, rootNavigator: true).canPop()) {
      Navigator.of(context, rootNavigator: true).pop();
    }
  }

  void _handleLoginFailure(String? message) {
    _hideLoadingDialog();
    _showErrorSnackBar('Đăng nhập thất bại: ${message ?? ''}');
  }

  void _handleLoginError(dynamic error) {
    _hideLoadingDialog();
    debugPrint('Facebook login error: $error');
    _showErrorSnackBar(_getErrorMessage(error));
  }

  void _showErrorSnackBar(String message) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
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
