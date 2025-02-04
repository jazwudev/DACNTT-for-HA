import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class TestService {
  static late String baseUrl;

  static void initialize() {
    if (kIsWeb) {
      baseUrl = 'http://localhost:3006/api/tests';
    } else if (Platform.isAndroid) {
      // baseUrl = 'http://10.0.2.2:3006/api/tests';
      baseUrl = 'http://192.168.1.9:3006/api/tests';
    } else if (Platform.isIOS) {
      // baseUrl = 'http://localhost:3006/api/tests';
      // baseUrl = 'http://108.108.100.225:3006/api/tests';
      baseUrl = 'http://192.168.1.4:3006/api/tests';
    } else {
      baseUrl = 'http://192.168.1.13:3006/api/tests';
    }
  }

  static Future<Map<String, dynamic>> getTests() async {
    try {
      final response = await http.get(Uri.parse("$baseUrl/"));
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception("Failed to load tests");
      }
    } catch (e) {
      throw Exception("Error: $e");
    }
  }

  static Future<Map<String, dynamic>> getTestQuestions(String testId) async {
    try {
      final response = await http.get(Uri.parse("$baseUrl/$testId/questions"));
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception("Failed to load questions");
      }
    } catch (e) {
      throw Exception("Error: $e");
    }
  }

  Future<void> saveTestResult(int totalScore) async {
    String? userId;
    if (kIsWeb) {
      const FlutterSecureStorage secureStorage = FlutterSecureStorage();
      userId = await secureStorage.read(key: 'userId');
    } else {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      userId = prefs.getString('userId');
    }
    final response = await http.post(
      Uri.parse('$baseUrl/saveTestResult'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'userId': userId,
        'totalScore': totalScore,
      }),
    );
    if (response.statusCode != 201) {
      throw Exception('Failed to save test result');
    }
  }

static Future<Map<String, dynamic>> getTestResults(String userId) async {
  try {
    final response = await http.get(Uri.parse("$baseUrl/users/test-results/$userId"));


    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data is Map<String, dynamic> ? data : {};
    } else {
      throw Exception("Failed to load test results: ${response.statusCode}");
    }
  } catch (e) {
    print("Error in getTestResults: $e");
    return {};
  }
}
}
