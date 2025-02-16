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
    final data = await _userDataService.loadUserData();
    if (kDebugMode) {
      print("Loaded user data: $data");
    }
    _userData = data;
  }



  Future<Map<String, dynamic>> loadUserInfo() async {
    if (_userData == null) {
      await loadUserData();
    }

    if (_userData == null || !_userData!.containsKey('uid')) {
      throw 'User data is not loaded';
    }

    return await _userService.getUserProfile(_userData!['uid']);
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

    if (!context.mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(
          builder: (context) => kIsWeb ? const OnboardingDesktop() : const MobileOnboarding()),
      (route) => false,
    );
  }

  Future<void> updateProfile({
    required BuildContext context,
    required String displayName,
    required String username,
  }) async {
    try {
      if (_userData == null) {
        await loadUserData();
      }

      if (_userData == null || !_userData!.containsKey('uid') || !_userData!.containsKey('token')) {
        if(context.mounted) _showSnackBar(context, 'User not authenticated', Colors.red);
        return;
      }

      if (kDebugMode) {
        print("USERDATA: $_userData");
        print("TOKEN: ${_userData!['token']}");
      }

      var result = await _userService.updateUserProfile(
        userId: _userData!['uid'],
        token: _userData!['token'],
        displayName: displayName,
        username: username,
      );

      if (context.mounted) {
        _showSnackBar(
          context,
          result['success'] ? 'Cập nhật thành công!' : result['message'],
          result['success'] ? Colors.green : Colors.red,
        );
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error updating profile: $e');
      }
      if (context.mounted) {
        _showSnackBar(context, 'Error updating profile', Colors.red);
      }
    }
  }

  void _showSnackBar(BuildContext context, String message, Color color) {
    if (!context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
      ),
    );
  }

}
