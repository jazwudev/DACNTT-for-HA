import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class LessonService {
  final Dio _dio = Dio();
  final _storage = const FlutterSecureStorage();

  static late String baseUrl;

  static void initialize() {
    if (kIsWeb) {
      baseUrl = 'http://localhost:3002/api/lessons';
    } else if (Platform.isAndroid) {
      // baseUrl = 'http://10.0.2.2:3002/api/lessons';
      baseUrl = 'http://192.168.1.13:3002/api/lessons';
    } else if (Platform.isIOS) {
    // baseUrl = 'http://localhost:8080/api/users';
      // baseUrl = 'http://192.168.1.6:3004/api/users';
      // baseUrl = 'http://192.168.1.13:3002/api/users';
       baseUrl = 'http://192.168.1.4:3004/api/users';
    } else {
      baseUrl =
          'http://192.168.1.13:3002/api/lessons';
    }
  }

  Future<String?> _getToken() async {
    return await _storage.read(key: 'auth_token');
  }

  Future<Map<String, String>> _getHeaders() async {
    final token = await _getToken();
    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  Future<List<dynamic>> getAllLessons({
    int page = 1, 
    int limit = 10
  }) async {
    try {
      final headers = await _getHeaders();
      final response = await _dio.get(
        '$baseUrl/',
        queryParameters: {
          'page': page,
          'limit': limit
        },
        options: Options(headers: headers)
      );

      return response.data;
    } on DioException catch (e) {
      _handleError(e);
      rethrow;
    }
  }

  Future<Map<String, dynamic>?> getLessonById(String lessonId) async {
  try {
    var response = await _dio.get('$baseUrl/$lessonId');
    
    if (response.statusCode == 200) {
      return response.data;
    } else {
      return null;
    }
  } catch (e) {
    if (kDebugMode) {
      print("Error fetching lesson: $e");
    }
    return null;
  }
}

  Future<dynamic> createLesson(Map<String, dynamic> lessonData) async {
    try {
      final headers = await _getHeaders();
      final response = await _dio.post(
        '$baseUrl/',
        data: lessonData,
        options: Options(headers: headers)
      );

      return response.data;
    } on DioException catch (e) {
      _handleError(e);
      rethrow;
    }
  }

  Future<dynamic> updateLesson(String lessonId, Map<String, dynamic> updates) async {
    try {
      final headers = await _getHeaders();
      final response = await _dio.put(
        '$baseUrl/$lessonId',
        data: updates,
        options: Options(headers: headers)
      );

      return response.data;
    } on DioException catch (e) {
      _handleError(e);
      rethrow;
    }
  }

  Future<dynamic> deleteLesson(String lessonId) async {
    try {
      final headers = await _getHeaders();
      final response = await _dio.delete(
        '$baseUrl/$lessonId',
        options: Options(headers: headers)
      );

      return response.data;
    } on DioException catch (e) {
      _handleError(e);
      rethrow;
    }
  }

  Future<dynamic> completeLesson(String lessonId) async {
    try {
      final headers = await _getHeaders();
      final response = await _dio.post(
        '$baseUrl/$lessonId/complete',
        options: Options(headers: headers)
      );

      return response.data;
    } on DioException catch (e) {
      _handleError(e);
      rethrow;
    }
  }

  Future<List<dynamic>> getCompletedLessons() async {
    try {
      final headers = await _getHeaders();
      final response = await _dio.get(
        '$baseUrl/completed',
        options: Options(headers: headers)
      );

      return response.data;
    } on DioException catch (e) {
      _handleError(e);
      rethrow;
    }
  }

  void _handleError(DioException error) {
    String errorMessage = 'Unknown error occurred';
    
    if (error.response != null) {
      switch (error.response!.statusCode) {
        case 400:
          errorMessage = 'Bad Request';
          break;
        case 401:
          errorMessage = 'Unauthorized';
          break;
        case 403:
          errorMessage = 'Forbidden';
          break;
        case 404:
          errorMessage = 'Not Found';
          break;
        case 500:
          errorMessage = 'Internal Server Error';
          break;
      }

      if (kDebugMode) {
        print('API Error: $errorMessage');
      }
      if (kDebugMode) {
        print('Error details: ${error.response?.data}');
      }
    } else {
      if (kDebugMode) {
        print('Network Error: ${error.message}');
      }
    }
  }
}