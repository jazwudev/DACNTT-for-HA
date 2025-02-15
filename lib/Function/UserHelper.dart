import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

class UserDataService {
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  Future<Map<String, dynamic>?> loadUserData() async {
    try {
      String? userDataString;

      if (kIsWeb) {
        userDataString = await _storage.read(key: 'userData');
      } else {
        final prefs = await SharedPreferences.getInstance();
        userDataString = prefs.getString('userData');
      }

      if (userDataString != null && userDataString.isNotEmpty) {
        return jsonDecode(userDataString) as Map<String, dynamic>;
      }
    } catch (e) {
      debugPrint('Lỗi khi tải dữ liệu người dùng: $e');
    }
    return null;
  }
}
