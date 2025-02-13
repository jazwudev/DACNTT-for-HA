// ignore_for_file: use_build_context_synchronously

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:zap/Api/UserService.dart';
import 'package:zap/Desktop/SignInForm.dart';

class ProfileService {
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();
  final UserService _userService = UserService();

  Future<Map<String, dynamic>> loadUserInfo() async {
    try {
      String? userId = await _secureStorage.read(key: 'userId');
      if (userId == null) {
        throw 'User not found';
      }
      return await _userService.getUserProfile(userId);
    } catch (e) {
      if (kDebugMode) {
        print('Error loading user info: $e');
      }
      rethrow;
    }
  }

  Future<void> logout(BuildContext context) async {
    try {
      await _secureStorage.delete(key: 'userId');
      await _secureStorage.write(key: 'isLoggedIn', value: 'false');
      await _secureStorage.delete(key: 'token');
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => const SignInForm()),
        (route) => false,
      );
    } catch (e) {
      if (kDebugMode) {
        print('Error logging out: $e');
      }
    }
  }

  Future<void> updateProfile({
    required BuildContext context,
    required String displayName,
    required String username,
  }) async {
    try {
      String? userId = await _secureStorage.read(key: 'userId');
      String? token = await _secureStorage.read(key: 'token');

      if (userId == null || token == null) {
        if (kDebugMode) {
          print('User not authenticated: userId = $userId, token = $token');
        }
        _showSnackBar(context, 'User not authenticated', Colors.red);
        return;
      }

      var result = await _userService.updateUserProfile(
        userId: userId,
        token: token,
        displayName: displayName,
        username: username,
      );

      _showSnackBar(
        context,
        result['success'] ? 'Cập nhật thành công!' : result['message'],
        result['success'] ? Colors.green : Colors.red,
      );
    } catch (e) {
      if (kDebugMode) {
        print('Error updating profile: $e');
      }
      _showSnackBar(context, 'Error updating profile', Colors.red);
    }
  }

  void _showSnackBar(BuildContext context, String message, Color color) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (Navigator.of(context).mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(message),
            backgroundColor: color,
          ),
        );
      }
    });
  }
}
