import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:dio/dio.dart';

class UserService {
  static late String baseUrl;
  final Dio _dio = Dio();
  final FirebaseAuth _auth = FirebaseAuth.instance;
  static void initialize() {
    if (kIsWeb) {
      baseUrl = 'http://localhost:3004/api/users';
    } else if (Platform.isAndroid) {
      // baseUrl = 'http://10.0.2.2:3004/api/users';
      baseUrl = 'http://192.168.1.13:3004/api/users';
    } else if (Platform.isIOS) {
      // baseUrl = 'http://localhost:8080/api/users';
      // baseUrl = 'http://192.168.1.6:3004/api/users';
      baseUrl = 'http://192.168.1.13:3004/api/users';
    } else {
      baseUrl =
          'http://192.168.1.13:3004/api/users';
    }
  }

  Future<Map<String, dynamic>> register(
    String email, 
    String password, 
    String username, 
    String displayName
  ) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/register'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'email': email,
          'password': password,
          'username': username,
          'displayName': displayName,
        }),
      );

      if (response.statusCode == 201) {
        return jsonDecode(response.body);
      } else {
        final errorBody = jsonDecode(response.body);
        throw Exception(errorBody['message'] ?? 'Đăng ký thất bại');
      }
    } catch (e) {
      throw Exception('Lỗi kết nối: $e');
    }
  }

  Future<Map<String, dynamic>> verifyCode(String email, String verificationCode) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/verify-email'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'email': email,
          'verificationCode': verificationCode,
        }),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        final errorBody = jsonDecode(response.body);
        throw Exception(errorBody['message'] ?? 'Xác thực thất bại');
      }
    } catch (e) {
      throw Exception('Lỗi kết nối: $e');
    }
  }

  Future<void> loginWithCustomToken(String token) async {
    try {
      UserCredential userCredential = await _auth.signInWithCustomToken(token);
      if (kDebugMode) {
        print("User logged in: ${userCredential.user?.email}");
      }
    } catch (e) {
      if (kDebugMode) {
        print("Error logging in with custom token: $e");
      }
    }
  }
Future<Map<String, dynamic>> login(String email, String password) async {
  final url = Uri.parse('$baseUrl/login');

  try {
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: json.encode({
        'email': email,
        'password': password,
      }),
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      if (data['token'] == null) {
        throw Exception('Login response does not contain token');
      }
      return data;
    } else {
      throw Exception('Login failed: ${json.decode(response.body)['message']}');
    }
  } catch (error) {
    rethrow;
  }
}



  Future<void> saveUserInfo({
    required String uid,
    required String displayName,
    required String email,
    String? photoURL, 
    required String userType,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/saveUserInfo'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'uid': uid,
          'displayName': displayName,
          'email': email,
          'photoURL': photoURL,
          'userType': userType
        }),
      );

      if (response.statusCode == 200) {
        print('Thông tin người dùng đã được lưu thành công');
      } else {
        print('Lỗi khi lưu thông tin người dùng: ${response.body}');
      }
    } catch (error) {
      print('Lỗi kết nối: $error');
    }
  }

  Future<Map<String, dynamic>> requestResetPassword(String email) async {
  try {
    final response = await _dio.post(
      '$baseUrl/request-reset-password',
      data: {
        'email': email,
      },
    );
    
    return {
      'success': true,
      'message': response.data['message']
    };
  } on DioException catch (e) {
    return _handleError(e);
  }
}

Future<Map<String, dynamic>> verifyResetPasswordCode({
  required String email, 
  required String resetCode
}) async {
  try {
    final response = await _dio.post(
      '$baseUrl/verify-reset-code',
      data: {
        'email': email,
        'resetCode': resetCode,
      },
    );
    
    return {
      'success': true,
      'message': response.data['message'],
      'userId': response.data['userId']
    };
  } on DioException catch (e) {
    return _handleError(e);
  }
}

Future<Map<String, dynamic>> resetPassword({
  required String userId, 
  required String newPassword
}) async {
  try {
    final response = await _dio.post(
      '$baseUrl/reset-password',
      data: {
        'userId': userId,
        'newPassword': newPassword,
      },
    );
    
    return {
      'success': true,
      'message': response.data['message']
    };
  } on DioException catch (e) {
    return _handleError(e);
  }
}


  Map<String, dynamic> _handleError(DioException e) {
    String errorMessage = 'Đã xảy ra lỗi không xác định';
    
    if (e.response != null) {
      errorMessage = e.response?.data['message'] ?? errorMessage;
    } else if (e.type == DioExceptionType.connectionTimeout) {
      errorMessage = 'Kết nối mạng bị gián đoạn';
    } else if (e.type == DioExceptionType.receiveTimeout) {
      errorMessage = 'Nhận phản hồi quá lâu';
    }

    return {
      'success': false,
      'message': errorMessage
    };
  }
   
Future<Map<String, dynamic>> getUserProfile(String userId) async {
    final url = Uri.parse('$baseUrl/profile/$userId');

    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception('Failed to load user profile');
      }
    } catch (error) {
      rethrow;
    }
  }

  Future<Map<String, dynamic>> updateUserProfile(String token, String fullName, String username) async {
    final response = await http.put(
      Uri.parse('$baseUrl/profile'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: json.encode({
        'fullName': fullName,
        'username': username,
      }),
    );

    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception('Failed to update profile: ${response.body}');
    }
  }

  Future<Map<String, dynamic>> sendNotification(List<String> userIds, String title, String body, Map<String, dynamic> data) async {
    final response = await http.post(
      Uri.parse('$baseUrl/send-notification'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({
        'userIds': userIds,
        'title': title,
        'body': body,
        'data': data,
      }),
    );

    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception('Failed to send notification: ${response.body}');
    }
  }

  static Future<Map<String, dynamic>> checkIn(String uid) async {
    final url = Uri.parse('$baseUrl/attendance/check-in');
    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'uid': uid}),
      );

      if (response.statusCode == 200) {
        return {
          'success': true,
          'data': jsonDecode(response.body),
        };
      } else {
        return {
          'success': false,
          'message': jsonDecode(response.body)['message'] ?? 'Điểm danh thất bại.',
        };
      }
    } catch (error) {
      return {
        'success': false,
        'message': 'Không thể kết nối đến server.',
        'error': error.toString(),
      };
    }
  }

  static Future<Map<String, dynamic>> getAttendanceHistory(String uid) async {
    final url = Uri.parse('$baseUrl/attendance/history/$uid');
    try {
      final response = await http.get(
        url,
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        return {
          'success': true,
          'data': jsonDecode(response.body),
        };
      } else {
        return {
          'success': false,
          'message': jsonDecode(response.body)['message'] ?? 'Không lấy được lịch sử điểm danh.',
        };
      }
    } catch (error) {
      return {
        'success': false,
        'message': 'Không thể kết nối đến server.',
        'error': error.toString(),
      };
    }
  }


}