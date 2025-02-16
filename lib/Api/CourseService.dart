import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:zap/Api/utils/DeviceUtils.dart';

class CourseService {
  static late String baseUrl;

  static void initialize() {
    if (kIsWeb) {
      baseUrl = 'http://localhost:3000/course';
    } else if (Platform.isAndroid) {
      baseUrl = DeviceUtils.isEmulator()
          ? 'http://10.0.2.2:3000/course'
          : 'https://zapapp-nguyenhoanganh411-nguyenhoanganhs-projects.vercel.app/course';
    } else if (Platform.isIOS) {
      baseUrl = 'http://localhost:3000/course';
    } else {
      baseUrl = 'https://zapapp-nguyenhoanganh411-nguyenhoanganhs-projects.vercel.app/course';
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
