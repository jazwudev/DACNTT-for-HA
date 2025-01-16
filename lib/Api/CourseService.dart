import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class CourseService {
  static late String baseUrl;

  static void initialize() {
    if (kIsWeb) {
      baseUrl = 'http://localhost:3000/api/courses';
    } else if (Platform.isAndroid) {
      // baseUrl = 'http://10.0.2.2:3000/api/courses';
      baseUrl = 'http://192.168.1.13:3000/api/courses';
    } else if (Platform.isIOS) {
      // baseUrl = 'http://localhost:8080/api/users';
      // baseUrl = 'http://192.168.1.6:3004/api/users';
      // baseUrl = 'http://192.168.1.13:3004/api/users';
      baseUrl = 'http://192.168.1.7:3000/api/courses';
    } else {
      baseUrl = 'http://192.168.1.13:3000/api/courses';
    }
  }

  Future<Map<String, dynamic>> createCourse(
      Map<String, dynamic> courseData) async {
    final response = await http.post(
      Uri.parse('$baseUrl/'),
      headers: {
        'Content-Type': 'application/json',
      },
      body: jsonEncode(courseData),
    );

    if (response.statusCode == 201) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to create course');
    }
  }

  Future<List<Map<String, dynamic>>> getAllCourses() async {
    final response = await http.get(
      Uri.parse('$baseUrl/'),
      headers: {
        'Content-Type': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      List<dynamic> courses = jsonDecode(response.body);
      return courses
          .map((course) => Map<String, dynamic>.from(course))
          .toList();
    } else {
      throw Exception('Failed to load courses');
    }
  }

  Future<Map<String, dynamic>> getCourseById(String courseId) async {
    final response = await http.get(
      Uri.parse('$baseUrl/$courseId'),
      headers: {
        'Content-Type': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to load course');
    }
  }

  Future<Map<String, dynamic>> updateCourse(
      String courseId, Map<String, dynamic> courseData) async {
    final response = await http.put(
      Uri.parse('$baseUrl/$courseId'),
      headers: {
        'Content-Type': 'application/json',
      },
      body: jsonEncode(courseData),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to update course');
    }
  }

  Future<Map<String, dynamic>> deleteCourse(String courseId) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/$courseId'),
      headers: {
        'Content-Type': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to delete course');
    }
  }

  Future<List<Map<String, dynamic>>> searchCourses(String query) async {
    final response = await http.get(
      Uri.parse('$baseUrl/search?query=$query'),
      headers: {
        'Content-Type': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      List<dynamic> courses = jsonDecode(response.body);
      return courses
          .map((course) => Map<String, dynamic>.from(course))
          .toList();
    } else {
      throw Exception('Failed to search courses');
    }
  }
}
