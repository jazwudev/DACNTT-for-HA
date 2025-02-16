import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'package:zap/Admin/tab_admin/models/UserModel.dart';


import '../Admin/tab_admin/models/CourseModel.dart';

class AdminService {
  static late String baseUrl;

  static Future<void> initialize() async {
    // if (kIsWeb) {
    //   baseUrl = 'http://localhost:3000/admin';
    // } else if (Platform.isAndroid) {
    //   bool emulator = await DeviceUtils.isEmulator();
    //   baseUrl = emulator
    //       ? 'http://10.0.2.2:3000/admin'
    //       : 'https://zapapp-nguyenhoanganh411-nguyenhoanganhs-projects.vercel.app/admin';
    // } else if (Platform.isIOS) {
    //   baseUrl = 'http://localhost:3000/admin';
    // } else {
      baseUrl = 'https://zapapp-nguyenhoanganh411-nguyenhoanganhs-projects.vercel.app/admin';
    // }
  }

  static Future<List<dynamic>> getNotificationsByUserId(String userId) async {
    final response = await http.get(
      Uri.parse('$baseUrl/getNotifications/$userId'),
    );

    if (response.statusCode == 200) {
      List<dynamic> notifications = json.decode(response.body);
      return notifications;
    } else if (response.statusCode == 404) {
      throw Exception('Không có thông báo cho người dùng này');
    } else {
      throw Exception('Đã xảy ra lỗi khi gọi API');
    }
  }

  Future<bool> sendNotification({
    required String title,
    required String body,
    List<String>? userIds,
    DateTime? scheduledTime,
  }) async {
    try {
      final url = Uri.parse("$baseUrl/sendNotification");

      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "title": title,
          "body": body,
          "userIds": userIds,
          "scheduledTime": scheduledTime?.toIso8601String(),
        }),
      );

      if (response.statusCode == 200) {
        return true;
      } else {
        return false;
      }
    } catch (e) {
      throw Exception("Không thể gửi thông báo: $e");
    }
  }

  static Future<Map<String, dynamic>> addReadingExercise({
    required String id,
    required String title,
    required String content,
    required List<Map<String, dynamic>> questions,
  }) async {
    try {
      final uri = Uri.parse('$baseUrl/reading-exercises');
      final response = await http.post(
        uri,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'id': id,
          'title': title,
          'content': content,
          'questions': questions,
        }),
      );

      if (response.statusCode == 201) {
        return jsonDecode(response.body);
      } else {
        throw Exception(
            'Failed to add reading exercise: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error adding reading exercise: $e');
    }
  }

  static Future<Map<String, dynamic>> updateReadingExercise({
    required String id,
    required String title,
    required String content,
    required List<Map<String, dynamic>> questions,
  }) async {
    try {
      final uri = Uri.parse('$baseUrl/reading-exercises/$id');
      final response = await http.patch(
        uri,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'title': title,
          'content': content,
          'questions': questions,
        }),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception(
            'Failed to update reading exercise: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error updating reading exercise: $e');
    }
  }

  static Future<Map<String, dynamic>> addListeningExercise({
    required String title,
    required String level,
    required String transcript,
    required List<Map<String, dynamic>> exercises,
    required Map<String, dynamic> answers,
    Uint8List? audioFile,
  }) async {
    try {
      var uri = Uri.parse('$baseUrl/listening-exercises');
      var request = http.MultipartRequest('POST', uri);

      request.fields['title'] = title;
      request.fields['level'] = level;
      request.fields['transcript'] = transcript;
      request.fields['exercises'] = jsonEncode(exercises);
      request.fields['answers'] = jsonEncode(answers);

      if (audioFile != null) {
        var multipartFile = http.MultipartFile.fromBytes(
          'audioFile',
          audioFile,
          filename: 'audio.mp3',
        );
        request.files.add(multipartFile);
      }

      var response = await request.send();
      if (response.statusCode == 201) {
        var responseData = await response.stream.bytesToString();
        return jsonDecode(responseData);
      } else {
        throw Exception(
            'Failed to add listening exercise: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error adding listening exercise: $e');
    }
  }

  static Future<Map<String, dynamic>> updateListeningExercise({
    required String id,
    required String title,
    required String level,
    required String transcript,
    required Map<String, dynamic> exercises,
    required Map<String, dynamic> answers,
    String? audioUrl,
  }) async {
    try {
      final uri = Uri.parse('$baseUrl/listening-exercises/$id');
      final response = await http.patch(
        uri,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'title': title,
          'level': level,
          'transcript': transcript,
          'exercises': exercises,
          'answers': answers,
          'audio_url': audioUrl,
        }),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception(
            'Failed to update listening exercise: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error updating listening exercise: $e');
    }
  }

  Future<void> addWritingTopic(String id, String topic, String category) async {
    final url = Uri.parse('$baseUrl/writing-topics');
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: json.encode({
        'id': id,
        'topic': topic,
        'category': category,
      }),
    );

    if (response.statusCode != 201) {
      throw Exception('Failed to add writing topic: ${response.body}');
    }
  }

  Future<void> updateWritingTopic(
      String id, String topic, String category) async {
    final url = Uri.parse('$baseUrl/writing-topics/$id');
    final response = await http.put(
      url,
      headers: {'Content-Type': 'application/json'},
      body: json.encode({
        'topic': topic,
        'category': category,
      }),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to update writing topic: ${response.body}');
    }
  }

  Future<void> addSpeakingExercise(Map<String, dynamic> exerciseData) async {
    final url = Uri.parse('$baseUrl/speaking-exercises');
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: json.encode(exerciseData),
    );

    if (response.statusCode == 201) {
      if (kDebugMode) {
        print('Speaking exercise added successfully');
      }
    } else {
      throw Exception('Failed to add speaking exercise');
    }
  }

  Future<void> updateSpeakingExercise(
      String id, Map<String, dynamic> exerciseData) async {
    final url = Uri.parse('$baseUrl/speaking-exercises/$id');
    final response = await http.put(
      url,
      headers: {'Content-Type': 'application/json'},
      body: json.encode(exerciseData),
    );

    if (response.statusCode == 200) {
      if (kDebugMode) {
        print('Speaking exercise updated successfully');
      }
    } else {
      throw Exception('Failed to update speaking exercise');
    }
  }

  static Future<void> addGrammarExercise(
      Map<String, dynamic> exerciseData) async {
    final url = Uri.parse('$baseUrl/grammar-exercises');
    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(exerciseData),
      );

      if (response.statusCode == 201) {
        if (kDebugMode) {
          print('Grammar exercise added successfully');
        }
      } else {
        if (kDebugMode) {
          print('Failed to add grammar exercise: ${response.body}');
        }
        throw Exception('Failed to add grammar exercise');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error adding grammar exercise: $e');
      }
      throw Exception('Error adding grammar exercise');
    }
  }

  static Future<void> updateGrammarExercise(
      String exerciseId, Map<String, dynamic> exerciseData) async {
    final url = Uri.parse('$baseUrl/grammar-exercises/$exerciseId');
    try {
      final response = await http.put(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(exerciseData),
      );

      if (response.statusCode == 200) {
        if (kDebugMode) {
          print('Grammar exercise updated successfully');
        }
      } else {
        if (kDebugMode) {
          print('Failed to update grammar exercise: ${response.body}');
        }
        throw Exception('Failed to update grammar exercise');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error updating grammar exercise: $e');
      }
      throw Exception('Error updating grammar exercise');
    }
  }

  static Future<void> deleteExercise(String skill, String id,
      {String? category}) async {
    try {
      final skillLower = skill.toLowerCase();
      final url = Uri.parse('$baseUrl/exercises/$skillLower/$id');

      final Map<String, String> body = {};
      if (skillLower == 'writing' && category != null) {
        body['category'] = category;
      }

      final response = await http.delete(
        url,
        body: body.isNotEmpty ? jsonEncode(body) : null,
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        const SnackBar(content: Text('Bài học đã được xóa thành công.'));
      } else {
        final errorMessage = jsonDecode(response.body)['message'];
        throw Exception('Failed to delete exercise: $errorMessage');
      }
    } catch (e) {
      throw Exception('Failed to delete exercise: $e');
    }
  }

  Future<List<Course>> getAllCourses() async {
    final url = Uri.parse('$baseUrl/courses');
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((course) => Course.fromMap(course)).toList();
    } else {
      throw Exception('Failed to load courses');
    }
  }

  Future<void> addCourse(Course course) async {
    final url = Uri.parse('$baseUrl/courses');
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(course.toMap()),
    );

    if (response.statusCode != 201) {
      throw Exception('Failed to add course');
    }
  }

  Future<Course> updateCourse(String id, Course course) async {
    final response = await http.put(
      Uri.parse('$baseUrl/courses/$id'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(course.toMap()),
    );
    if (response.statusCode == 200) {
      return Course.fromMap(jsonDecode(response.body));
    } else {
      throw Exception('Failed to update course');
    }
  }

  Future<void> deleteCourse(String id) async {
    final response = await http.delete(Uri.parse('$baseUrl/courses/$id'));
    if (response.statusCode != 200) {
      throw Exception('Failed to delete course');
    }
  }

// User

  Future<List<UserModel>> listUsers() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/users'));
      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        return data.entries.map((entry) {
          final userData = entry.value as Map<String, dynamic>;
          userData['uid'] = entry.key;
          return UserModel.fromMap(userData);
        }).toList();
      } else {
        throw Exception('Failed to load users: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to fetch users: $e');
    }
  }

  Future<Map<String, dynamic>> getUserById(String id) async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/users/$id'));
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Failed to load user: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to fetch user: $e');
    }
  }

  Future<Map<String, dynamic>> createUser(Map<String, dynamic> userData) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/users'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(userData),
      );
      if (response.statusCode == 201) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Failed to create user: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to create user: $e');
    }
  }

  Future<void> updateUser(String id, Map<String, dynamic> userData) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/users/$id'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(userData),
      );
      if (response.statusCode != 200) {
        throw Exception('Failed to update user: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to update user: $e');
    }
  }

  Future<void> deleteUser(String id) async {
    try {
      final response = await http.delete(Uri.parse('$baseUrl/users/$id'));
      if (response.statusCode != 200) {
        throw Exception('Failed to delete user: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to delete user: $e');
    }
  }

  Future<void> toggleUserStatus(String id) async {
    try {
      final response = await http.patch(Uri.parse('$baseUrl/users/$id/status'));
      if (response.statusCode != 200) {
        throw Exception('Failed to toggle user status: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to toggle user status: $e');
    }
  }

  Future<void> updateUserRole(String id, String role) async {
    try {
      final response = await http.patch(
        Uri.parse('$baseUrl/users/$id/role'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'role': role}),
      );
      if (response.statusCode != 200) {
        throw Exception('Failed to update user role: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to update user role: $e');
    }
  }
}
