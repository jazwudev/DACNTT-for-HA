// ignore_for_file: use_build_context_synchronously
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zap/Api/UserService.dart';
import 'package:zap/Desktop/OnboardingDesktop/onboarding_desktop.dart';
import 'package:zap/Function/UserHelper.dart';
import 'package:zap/Mobile_Screen/mobile_onboarding.dart';

class ProfileService {
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();
  final UserService _userService = UserService();
  
  Map<String, dynamic>? _userData;
  final UserDataService _userDataService = UserDataService();
  Future<void> loadUserData() async {
    _userData = await _userDataService.loadUserData();
  }

  Future<Map<String, dynamic>> loadUserInfo() async {
    try {
      if (_userData == null || !_userData!.containsKey('uid')) {
        throw 'User data is not loaded';
      }
      return await _userService.getUserProfile(_userData!['uid']);
    } catch (e) {
      if (kDebugMode) {
        print('Error loading user info: $e');
      }
      rethrow;
    }
  }

  Future<void> logout(BuildContext context) async {
    try {
      if (kIsWeb) {
        await Future.wait([
          _secureStorage.delete(key: 'userData'),
          _secureStorage.delete(key: 'isLoggedIn'),
        ]);
      } else {
        final prefs = await SharedPreferences.getInstance();
        await Future.wait([
          prefs.remove('userData'),
          prefs.remove('isLoggedIn'),
        ]);
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error clearing user data: $e');
      }
    }

    if (context.mounted) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => kIsWeb ? const OnboardingDesktop() : const MobileOnboarding()),
        (route) => false,
      );
    }
  }

  Future<void> updateProfile({
    required BuildContext context,
    required String displayName,
    required String username,
  }) async {
    try {
      if (_userData == null || !_userData!.containsKey('uid') || !_userData!.containsKey('token')) {
        _showSnackBar(context, 'User not authenticated', Colors.red);
        return;
      }

      var result = await _userService.updateUserProfile(
        userId: _userData!['uid'],
        token: _userData!['token'],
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
    if (!context.mounted) return;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: color,
        ),
      );
    });
  }
}
