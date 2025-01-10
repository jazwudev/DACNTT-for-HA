import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

class ChatService {
  static late String baseUrl;

  static void initialize() {
    if (kIsWeb) {
      baseUrl = 'http://localhost:3009/api/chat';
    } else if (Platform.isAndroid) {
      // baseUrl = 'http://10.0.2.2:3009/api/chat';
      baseUrl = 'http://192.168.1.13:3009/api/chat';
    } else if (Platform.isIOS) {
     // baseUrl = 'http://localhost:3009/api/users';
      // baseUrl = 'http://192.168.1.6:3009/api/users';
      baseUrl = 'http://192.168.1.13:3009/api/users';
    } else {
      baseUrl =
          'http://192.168.1.13:3009/api/chat';
    }
  }
  final Dio _dio = Dio(BaseOptions(
    baseUrl: baseUrl,
    connectTimeout: const Duration(seconds: 5),
    receiveTimeout: const Duration(seconds: 5),
  ));

  Future<void> addUserToGroup({
    required String groupId,
    required String userId,
  }) async {
    try {
      final response = await _dio.post(
        '$baseUrl/groups/$groupId/invite',
        options: Options(
          headers: {
            'Content-Type': 'application/json',
          },
        ),
        data: {
          'userId': userId,
        },
      );

      if (response.statusCode == 200) {
        final responseData = response.data;
        print('User added to group: ${responseData['message']}');
      } else {
        throw Exception(response.data['message'] ?? 'Failed to add user to group');
      }
    } on DioException catch (e) {
      print('Dio error adding user to group: ${e.message}');
      if (e.response != null) {
        throw Exception(e.response?.data['message'] ?? 'Failed to add user to group');
      } else {
        throw Exception('Network error: ${e.message}');
      }
    } catch (e) {
      print('Error adding user to group: $e');
      rethrow;
    }
  }
  
  Future<Map<String, dynamic>> createGroup({
    required String name,
    required String createdBy,
    required List<String> members,
  }) async {
    try {
      final response = await _dio.post('/groups', data: {
        'name': name,
        'createdBy': createdBy,
        'members': members,
      });
      return response.data;
    } on DioException catch (e) {
      throw Exception('Failed to create group: ${e.message}');
    }
  }

  Future<List<dynamic>> getUserGroups(String userId) async {
    try {
      final response = await _dio.get('/users/$userId/groups');
      return response.data;
    } on DioException catch (e) {
      throw Exception('Failed to fetch user groups: ${e.message}');
    }
  }

  Future<Map<String, dynamic>> sendMessage({
    required String groupId,
    required String senderId,
    required String content,
  }) async {
    try {
      final response = await _dio.post('/messages', data: {
        'groupId': groupId,
        'senderId': senderId,
        'content': content,
      });
      return response.data;
    } on DioException catch (e) {
      throw Exception('Failed to send message: ${e.message}');
    }
  }

  Future<List<dynamic>> getGroupMessages(String groupId) async {
    try {
      final response = await _dio.get('/groups/$groupId/messages');
      return response.data;
    } on DioException catch (e) {
      throw Exception('Failed to fetch group messages: ${e.message}');
    }
  }
}