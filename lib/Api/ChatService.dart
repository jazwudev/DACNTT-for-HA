import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:socket_io_client/socket_io_client.dart' as socket_io;

class ChatService {

  static socket_io.Socket? _socket;
  static Function(Map<String, dynamic>)? _onNewMessage;
  static late String baseUrl;

  static Future<void> initialize() async {
    // if (kIsWeb) {
    //   baseUrl = 'http://localhost:3000/chat';
    // } else if (Platform.isAndroid) {
    //   bool emulator = await DeviceUtils.isEmulator();
    //   baseUrl = emulator
    //       ? 'http://10.0.2.2:3000/chat'
    //       : 'https://zapapp-nguyenhoanganh411-nguyenhoanganhs-projects.vercel.app/chat';
    // } else if (Platform.isIOS) {
    //   baseUrl = 'http://localhost:3000/chat';
    // } else {
      baseUrl = 'https://zapapp-nguyenhoanganh411-nguyenhoanganhs-projects.vercel.app/chat';
    // }
  }

  final Dio _dio = Dio(BaseOptions(
    baseUrl: baseUrl,
    connectTimeout: const Duration(seconds: 5),
    receiveTimeout: const Duration(seconds: 5),
  ));

  static void dispose() {
    _socket?.disconnect();
    _socket = null;
  }

  static void initSocket({Function(Map<String, dynamic>)? onNewMessage}) {
    _onNewMessage = onNewMessage;

    _socket = socket_io.io(baseUrl, <String, dynamic>{
      'transports': ['websocket'],
      'autoConnect': true,
    });

    _socket?.on('connect', (_) {
      if (kDebugMode) {
        print('Connected to Socket.IO server');
      }
    });

    _socket?.on('disconnect', (_) {
      if (kDebugMode) {
        print('Disconnected from Socket.IO server');
      }
    });

    _socket?.on('newMessage', (data) {
      if (kDebugMode) {
        print('New message received: $data');
      }
      if (_onNewMessage != null) {
        _onNewMessage!(Map<String, dynamic>.from(data));
      }
    });

    _socket?.on('newMember', (data) {
      if (kDebugMode) {
        print('New member joined: $data');
      }
    });
  }

  static void joinGroup(String groupId) {
    _socket?.emit('joinGroup', groupId);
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

      _socket?.emit('sendMessage', {
        'groupId': groupId,
        'senderId': senderId,
        'content': content,
      });

      return response.data;
    } on DioException catch (e) {
      throw Exception('Failed to send message: ${e.message}');
    }
  }

  Future<void> markMessagesAsRead({
    required String groupId,
    required String userId,
  }) async {
    try {
      final response = await _dio.post(
        '/messages/markAsRead',
        data: {
          'groupId': groupId,
          'userId': userId,
        },
      );

      if (response.statusCode == 200) {
        if (kDebugMode) {
          print('Messages marked as read successfully');
        }
      } else {
        throw Exception(
            'Failed to mark messages as read: ${response.data['message']}');
      }
    } on DioException catch (e) {
      if (kDebugMode) {
        print('Dio error marking messages as read: ${e.message}');
      }
      if (e.response != null) {
        throw Exception(
            e.response?.data['message'] ?? 'Failed to mark messages as read');
      } else {
        throw Exception('Network error: ${e.message}');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error marking messages as read: $e');
      }
      rethrow;
    }
  }

  Future<int> getUnreadMessageCount(String groupId, String userId) async {
    final url = '$baseUrl/messages/unreadCount';

    try {
      final response = await _dio.get(
        url,
        queryParameters: {
          'groupId': groupId,
          'userId': userId,
        },
      );

      if (response.statusCode == 200) {
        final responseData = response.data;
        return responseData['unreadCount'] ?? 0;
      } else {
        throw Exception(
            'Failed to fetch unread message count: ${response.data}');
      }
    } on DioException catch (e) {
      if (kDebugMode) {
        print('Dio error fetching unread message count: ${e.message}');
      }
      if (e.response != null) {
        throw Exception(e.response?.data['message'] ??
            'Failed to fetch unread message count');
      } else {
        throw Exception('Network error: ${e.message}');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error fetching unread message count: $e');
      }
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

  Future<void> addUserToGroup({
    required String groupId,
    required String userId,
  }) async {
    try {
      final response = await _dio.post(
        '/groups/$groupId/invite',
        data: {
          'userId': userId,
        },
      );

      if (response.statusCode == 200) {
        final responseData = response.data;
        if (kDebugMode) {
          print('User added to group: ${responseData['message']}');
        }

        _socket?.emit('newMember', {
          'groupId': groupId,
          'userId': userId,
        });
      } else {
        throw Exception(
            response.data['message'] ?? 'Failed to add user to group');
      }
    } on DioException catch (e) {
      if (kDebugMode) {
        print('Dio error adding user to group: ${e.message}');
      }
      if (e.response != null) {
        throw Exception(
            e.response?.data['message'] ?? 'Failed to add user to group');
      } else {
        throw Exception('Network error: ${e.message}');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error adding user to group: $e');
      }
      rethrow;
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

  Future<List<dynamic>> getUserGroups(String userId) async {
    try {
      final response = await _dio.get('/users/$userId/groups');
      return response.data;
    } on DioException catch (e) {
      throw Exception('Failed to fetch user groups: ${e.message}');
    }
  }
}
