import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class LessonApiService {
  final Dio _dio = Dio();
  final _storage = const FlutterSecureStorage();

  static late String baseUrl;

  static void initialize() {
    if (kIsWeb) {
      baseUrl = 'http://localhost:8080/api';
    } else if (Platform.isAndroid) {
      // baseUrl = 'http://10.0.2.2:8080/api';
      baseUrl = 'http://192.168.1.3:3002/api';
    } else if (Platform.isIOS) {
      // baseUrl = 'http://localhost:8080/api';
      baseUrl = 'http://192.168.1.6:8080/api';
    } else {
      baseUrl =
          'http://192.168.1.6:8080/api';
    }
  }

  // Lấy token từ storage
  Future<String?> _getToken() async {
    return await _storage.read(key: 'auth_token');
  }

  // Cấu hình header cho request
  Future<Map<String, String>> _getHeaders() async {
    final token = await _getToken();
    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  // Lấy danh sách bài học
  Future<List<dynamic>> getAllLessons({
    int page = 1, 
    int limit = 10
  }) async {
    try {
      final headers = await _getHeaders();
      final response = await _dio.get(
        '$baseUrl/lessons',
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

  // Lấy chi tiết bài học theo ID
  Future<dynamic> getLessonById(String lessonId) async {
    try {
      final headers = await _getHeaders();
      final response = await _dio.get(
        '$baseUrl/lessons/$lessonId',
        options: Options(headers: headers)
      );

      return response.data;
    } on DioException catch (e) {
      _handleError(e);
      rethrow;
    }
  }

  // Tạo bài học mới
  Future<dynamic> createLesson(Map<String, dynamic> lessonData) async {
    try {
      final headers = await _getHeaders();
      final response = await _dio.post(
        '$baseUrl/lessons',
        data: lessonData,
        options: Options(headers: headers)
      );

      return response.data;
    } on DioException catch (e) {
      _handleError(e);
      rethrow;
    }
  }

  // Cập nhật bài học
  Future<dynamic> updateLesson(String lessonId, Map<String, dynamic> updates) async {
    try {
      final headers = await _getHeaders();
      final response = await _dio.put(
        '$baseUrl/lessons/$lessonId',
        data: updates,
        options: Options(headers: headers)
      );

      return response.data;
    } on DioException catch (e) {
      _handleError(e);
      rethrow;
    }
  }

  // Xóa bài học
  Future<dynamic> deleteLesson(String lessonId) async {
    try {
      final headers = await _getHeaders();
      final response = await _dio.delete(
        '$baseUrl/lessons/$lessonId',
        options: Options(headers: headers)
      );

      return response.data;
    } on DioException catch (e) {
      _handleError(e);
      rethrow;
    }
  }

  // Đánh dấu hoàn thành bài học
  Future<dynamic> completeLesson(String lessonId) async {
    try {
      final headers = await _getHeaders();
      final response = await _dio.post(
        '$baseUrl/lessons/$lessonId/complete',
        options: Options(headers: headers)
      );

      return response.data;
    } on DioException catch (e) {
      _handleError(e);
      rethrow;
    }
  }

  // Lấy danh sách bài học đã hoàn thành
  Future<List<dynamic>> getCompletedLessons() async {
    try {
      final headers = await _getHeaders();
      final response = await _dio.get(
        '$baseUrl/lessons/completed',
        options: Options(headers: headers)
      );

      return response.data;
    } on DioException catch (e) {
      _handleError(e);
      rethrow;
    }
  }

  // Xử lý lỗi
  void _handleError(DioException error) {
    String errorMessage = 'Unknown error occurred';
    
    if (error.response != null) {
      switch (error.response!.statusCode) {
        case 400:
          errorMessage = 'Bad Request';
          break;
        case 401:
          errorMessage = 'Unauthorized';
          // Có thể thực hiện đăng xuất hoặc refresh token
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
      
      // In ra log hoặc hiển thị thông báo lỗi
      print('API Error: $errorMessage');
      print('Error details: ${error.response?.data}');
    } else {
      // Lỗi kết nối
      print('Network Error: ${error.message}');
    }
  }
}

// Ví dụ sử dụng
class LessonService {
  final LessonApiService _apiService = LessonApiService();

  Future<void> fetchLessons() async {
    try {
      final lessons = await _apiService.getAllLessons();
      // Xử lý danh sách bài học
      print(lessons);
    } catch (e) {
      // Xử lý lỗi
      print('Failed to fetch lessons: $e');
    }
  }

  Future<void> createNewLesson() async {
    try {
      final newLesson = {
        'title': 'New Lesson',
        'content': 'Lesson content here',
        'exercises': [],
        'quizzes': []
      };

      final result = await _apiService.createLesson(newLesson);
      // Xử lý kết quả tạo bài học
      print(result);
    } catch (e) {
      // Xử lý lỗi
      print('Failed to create lesson: $e');
    }
  }
}
