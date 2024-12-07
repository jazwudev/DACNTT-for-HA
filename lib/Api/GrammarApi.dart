import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class GrammarApi {
  static late String _baseUrl;

  // Initialize base URL for different platforms
  static void initialize() {
    if (kIsWeb) {
      _baseUrl = 'http://localhost:8080/api/grammar';
    } else {
      _baseUrl = 'http://10.0.2.2:8080/api/grammar';
    }
  }

  // Default lessons stored in the frontend


static Future<bool> autoAddLessonsFromFrontend(List<Map<String, dynamic>> lessons) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/auto-add'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'lessons': lessons}),
    );
    return response.statusCode == 201;
  }

  // Fetch all grammar lessons
  static Future<List<Map<String, dynamic>>> getAllLessons() async {
    try {
      final response = await http.get(Uri.parse('$_baseUrl/'));
      if (response.statusCode == 200) {
        List<dynamic> data = jsonDecode(response.body);
        return data.map((lesson) => lesson as Map<String, dynamic>).toList();
      } else {
        throw Exception('Failed to fetch grammar lessons');
      }
    } catch (error) {
      print('Error fetching grammar lessons: $error');
      return [];
    }
  }

  // Fetch lesson by ID
  static Future<Map<String, dynamic>?> getLessonById(String id) async {
    try {
      final response = await http.get(Uri.parse('$_baseUrl/$id'));
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else if (response.statusCode == 404) {
        print('Lesson not found');
        return null;
      } else {
        throw Exception('Failed to fetch grammar lesson');
      }
    } catch (error) {
      print('Error fetching grammar lesson: $error');
      return null;
    }
  }

 static Future<bool> addLesson(String id, String title, String content, String exercise, String answer) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/'),
      body: {
        'id': id,
        'title': title,
        'content': content,
        'exercise': exercise,
        'answer': answer,
      },
    );

    return response.statusCode == 201;
  }
static Future<bool> checkAnswer(String lessonId, String userAnswer) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/checkAnswer'),
      body: {
        'lessonId': lessonId,
        'userAnswer': userAnswer,
      },
    );

    return response.statusCode == 200;
  }

}
