import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:zap/Function/UserHelper.dart';

class TestService {
  Map<String, dynamic>? _userData;
  final UserDataService _userDataService = UserDataService();
  Future<void> loadUserData() async {
    _userData = await _userDataService.loadUserData();
  }

  static late String baseUrl;

  static Future<void> initialize() async {
    // if (kIsWeb) {
    //   baseUrl = 'http://localhost:3000/exercise';
    // } else if (Platform.isAndroid) {
    //   bool emulator = await DeviceUtils.isEmulator();
    //   baseUrl = emulator
    //       ? 'http://10.0.2.2:3000/exercise'
    //       : 'https://zapapp-nguyenhoanganh411-nguyenhoanganhs-projects.vercel.app/exercise';
    // } else if (Platform.isIOS) {
    //   baseUrl = 'http://localhost:3000/exercise';
    // } else {
      baseUrl = 'https://zapapp-nguyenhoanganh411-nguyenhoanganhs-projects.vercel.app/exercise';
    // }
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
    final response = await http.post(
      Uri.parse('$baseUrl/saveTestResult'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'userId': _userData!['uid'],
        'totalScore': totalScore,
      }),
    );
    if (response.statusCode != 201) {
      throw Exception('Failed to save test result');
    }
  }

  static Future<Map<String, dynamic>> getTestResults(String userId) async {
    try {
      final response =
          await http.get(Uri.parse("$baseUrl/users/test-results/$userId"));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data is Map<String, dynamic> ? data : {};
      } else {
        throw Exception("Failed to load test results: ${response.statusCode}");
      }
    } catch (e) {
      if (kDebugMode) {
        print("Error in getTestResults: $e");
      }
      return {};
    }
  }
}
