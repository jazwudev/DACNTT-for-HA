import 'package:firebase_app_check/firebase_app_check.dart';

class Recaptcha {
  Future<String?> getRecaptchaToken() async {
    try {
      final token = await FirebaseAppCheck.instance.getToken();
      return token;
    } catch (e) {
      return null;
    }
  }
}