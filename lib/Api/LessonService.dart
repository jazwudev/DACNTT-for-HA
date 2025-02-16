import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

class LessonService {
  final Dio _dio = Dio();

  static late String baseUrl;

  static Future<void> initialize() async {
    if (kIsWeb) {
      baseUrl = 'http://localhost:3000/lesson';
    } else if (Platform.isAndroid) {
      // baseUrl = 'http://10.0.2.2:3000/lesson';
      baseUrl = 'http://192.168.1.2:3000/lesson';
    } else if (Platform.isIOS) {
      baseUrl = 'http://192.168.1.6:3000/lesson';
    } else {
      baseUrl = 'http://192.168.1.13:3000/lesson';
    }
  }

  Future<List<dynamic>> getAllLessons({int page = 1, int limit = 10}) async {
    try {
      final response = await _dio.get(
        '$baseUrl/',
        queryParameters: {'page': page, 'limit': limit},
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
      return response.statusCode == 200 ? response.data : null;
    } catch (e) {
      if (kDebugMode) {
        print("Error fetching lesson: $e");
      }
      return null;
    }
  }

  Future<dynamic> createLesson(Map<String, dynamic> lessonData) async {
    try {
      final response = await _dio.post('$baseUrl/', data: lessonData);
      return response.data;
    } on DioException catch (e) {
      _handleError(e);
      rethrow;
    }
  }

  Future<dynamic> updateLesson(
      String lessonId, Map<String, dynamic> updates) async {
    try {
      final response = await _dio.put('$baseUrl/$lessonId', data: updates);
      return response.data;
    } on DioException catch (e) {
      _handleError(e);
      rethrow;
    }
  }

  Future<dynamic> deleteLesson(String lessonId) async {
    try {
      final response = await _dio.delete('$baseUrl/$lessonId');
      return response.data;
    } on DioException catch (e) {
      _handleError(e);
      rethrow;
    }
  }

  Future<dynamic> completeLesson(String lessonId) async {
    try {
      final response = await _dio.post('$baseUrl/$lessonId/complete');
      return response.data;
    } on DioException catch (e) {
      _handleError(e);
      rethrow;
    }
  }

  Future<List<dynamic>> getCompletedLessons() async {
    try {
      final response = await _dio.get('$baseUrl/completed');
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
        print('Error details: ${error.response?.data}');
      }
    } else {
      if (kDebugMode) {
        print('Network Error: ${error.message}');
      }
    }
  }
}
