import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class PersonalizedService {
  static late String baseUrl;

  static Future<void> initialize() async {
    // if (kIsWeb) {
    //   baseUrl = 'http://localhost:3000/personalized';
    // } else if (Platform.isAndroid) {
    //   bool emulator = await DeviceUtils.isEmulator();
    //   baseUrl = emulator
    //       ? 'http://10.0.2.2:3000/personalized'
    //       : 'https://zapapp-nguyenhoanganh411-nguyenhoanganhs-projects.vercel.app/personalized';
    // } else if (Platform.isIOS) {
    //   baseUrl = 'http://localhost:3000/personalized';
    // } else {
      baseUrl = 'https://zapapp-nguyenhoanganh411-nguyenhoanganhs-projects.vercel.app/personalized';
    // }
  }

  Future<Map<String, dynamic>> getPersonalizedRecommendations(
      String userId) async {
    final url = Uri.parse('$baseUrl/personalized-recommendations/$userId');
    final response = await http.get(url);

    if (response.statusCode == 200) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    } else {
      throw Exception(
          'Error fetching recommendations: ${response.statusCode} ${response.body}');
    }
  }

  Future<Map<String, dynamic>> updateUserProfile({
    required String userId,
    String? displayName,
    String? level,
    List<String>? learningGoals,
    List<String>? preferredTopics,
    String? preferredLearningStyle,
  }) async {
    final url = Uri.parse('$baseUrl/user-profile');

    final Map<String, dynamic> payload = {
      'userId': userId,
      'displayName': displayName,
      'level': level,
      'learningGoals': learningGoals,
      'preferredTopics': preferredTopics,
      'preferredLearningStyle': preferredLearningStyle,
    }..removeWhere((key, value) => value == null);

    final response = await http.patch(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(payload),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception(
          'Error updating user profile: ${response.statusCode} ${response.body}');
    }
  }

  Future<void> addLearningHistory({
    required String userId,
    required String lessonType,
    required String lessonId,
    required int score,
    required int duration,
  }) async {
    final url = Uri.parse('$baseUrl/');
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
      if (kDebugMode) {
        print('Learning history added successfully.');
      }
    } else {
      throw Exception(
          'Failed to add learning history. Status code: ${response.statusCode}');
    }
  }

  Future<List<Map<String, dynamic>>> getLearningHistory(
      {required String userId}) async {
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
