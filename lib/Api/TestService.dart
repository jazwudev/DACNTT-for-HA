import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class TestService {
  static late String baseUrl;

  static void initialize() {
    if (kIsWeb) {
      baseUrl = 'http://localhost:3006/api/tests';
    } else if (Platform.isAndroid) {
      // baseUrl = 'http://10.0.2.2:3006/api/tests';
      baseUrl = 'http://192.168.1.13:3006/api/tests';
    } else if (Platform.isIOS) {
      // baseUrl = 'http://localhost:3006/api/tests';
      // baseUrl = 'http://192.168.1.13:3006/api/tests';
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

  static Future<Map<String, dynamic>> submitTest(
    String testId,
    String userId,
    List<int> answers,
  ) async {
    try {
      if (testId.isEmpty || userId.isEmpty || answers.isEmpty) {
        throw Exception("Dữ liệu đầu vào không hợp lệ");
      }

      final response = await http.post(
        Uri.parse("$baseUrl/$testId/submit"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"userId": userId, "answers": answers}),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception("Failed to submit test: ${response.statusCode}");
      }
    } catch (e) {
      throw Exception("Error: $e");
    }
  }

  static Future<Map<String, dynamic>> getTestResults(String userId) async {
    try {
      final response =
          await http.get(Uri.parse("$baseUrl/$userId/test-results"));
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception("Failed to load test results");
      }
    } catch (e) {
      throw Exception("Error: $e");
    }
  }
}
