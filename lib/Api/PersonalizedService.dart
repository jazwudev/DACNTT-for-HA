import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class PersonalizedService {
  final _storage = const FlutterSecureStorage();

  static late String baseUrl;
  String? userId;

  Future<void> loadUserId() async {
    if (kIsWeb) {
      userId = await _storage.read(key: 'userId');
    } else {
      SharedPreferences pref = await SharedPreferences.getInstance();
      userId = pref.getString('userId');
    }
  }

  static void initialize() {
    if (kIsWeb) {
      baseUrl = 'http://localhost:3013/api/personalized';
    } else if (Platform.isAndroid) {
      // baseUrl = 'http://10.0.2.2:3013/api/personalized';
      baseUrl = 'http://192.168.1.9:3013/api/personalized';
    } else if (Platform.isIOS) {
      baseUrl = 'http://108.108.100.225:3013/api/personalized';
    } else {
      baseUrl = 'http://192.168.1.13:3013/api/personalized';
    }
  }

  Future<void> addLearningHistory({
    required String lessonType,
    required String lessonId,
    required int score,
    required int duration,
  }) async {
    if (userId == null) {
      throw Exception('User ID is not loaded.');
    }

    final url = Uri.parse('$baseUrl/learning-history');
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'userId': userId,
        'lessonType': lessonType,
        'lessonId': lessonId,
        'score': score,
        'duration': duration,
      }),
    );

    if (response.statusCode == 201) {
      print('Learning history added successfully.');
    } else {
      throw Exception(
          'Failed to add learning history. Status code: ${response.statusCode}');
    }
  }

  Future<List<Map<String, dynamic>>> getLearningHistory() async {
    if (userId == null) {
      throw Exception('User ID is not loaded.');
    }

    final url = Uri.parse('$baseUrl/$userId');
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.cast<Map<String, dynamic>>();
    } else {
      throw Exception(
          'Failed to fetch learning history. Status code: ${response.statusCode}');
    }
  }
}
