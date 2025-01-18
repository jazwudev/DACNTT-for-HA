import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import 'package:my_project/Admin/tab_admin/models/UserModel.dart';

import '../Admin/tab_admin/models/CourseModel.dart';

class AdminService {
  static late String baseUrl;


  static void initialize() {
    if (kIsWeb) {
      baseUrl = 'http://localhost:3010/api/admin';
    } else if (Platform.isAndroid) {
      // baseUrl = 'http://10.0.2.2:3010/api/admin';
      baseUrl = 'http://192.168.1.13:3010/api/admin';
    } else if (Platform.isIOS) {
      baseUrl = 'http://192.168.1.7:3010/api/admin';

      // baseUrl = 'http://192.168.1.13:3010/api/admin';
    } else {
      baseUrl = 'http://192.168.1.13:3010/api/admin';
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
