import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:flutter/foundation.dart';

class Recaptcha {
  Future<String?> getRecaptchaToken() async {
    try {
      final token = await FirebaseAppCheck.instance.getToken();
      debugPrint("🛡 reCAPTCHA Token: $token");
      return token;
    } catch (e) {
      debugPrint("❌ Lỗi lấy reCAPTCHA Token: $e");
      return null;
    }
  }
}