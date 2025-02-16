import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:zap/Function/UserHelper.dart';

class TestService {
  static late String baseUrl;
  static Map<String, dynamic>? _userData;
  static final UserDataService _userDataService = UserDataService();
  static Completer<void>? _loadingCompleter;

  static Future<void> initialize() async {
    if (kIsWeb) {
      baseUrl = 'http://localhost:3000/exercise';
    } else if (Platform.isAndroid) {
      // baseUrl = 'http://10.0.2.2:3000/exercise';
      baseUrl = 'http://192.168.1.2:3000/exercise';
    } else if (Platform.isIOS) {
      baseUrl = 'http://192.168.1.6:3000/exercise'; // Chỉ giữ một giá trị
    } else {
      baseUrl = 'http://192.168.1.13:3000/exercise';
    }

    await loadUserData();
  }

  static Future<void> loadUserData() async {
    if (_userData != null) return; // Nếu đã có dữ liệu thì không tải lại

    if (_loadingCompleter == null || _loadingCompleter!.isCompleted) {
      _loadingCompleter = Completer<void>();
      try {
        _userData = await _userDataService.loadUserData();
        _loadingCompleter!.complete();
      } catch (e) {
        _loadingCompleter!.completeError(e);
        debugPrint("Error loading user data: $e");
      }
    }

    return _loadingCompleter!.future;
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
