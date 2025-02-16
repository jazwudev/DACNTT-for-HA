import 'dart:async';
import 'dart:convert';
import 'dart:io';
// import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:dio/dio.dart';
import 'package:http_parser/http_parser.dart';
import 'package:zap/Function/UserHelper.dart';
import 'package:logger/logger.dart'; // Thêm import logger

// Tạo instance của Logger
final Logger logger = Logger(
  printer: PrettyPrinter(
    methodCount: 2, // Số dòng stack trace hiển thị
    errorMethodCount: 8,
    lineLength: 120,
    colors: true,
    printEmojis: true,
  ),
);

class UserService {
  final Dio _dio = Dio();
  static late String baseUrl;
  static Map<String, dynamic>? _userData;
  static final UserDataService _userDataService = UserDataService();
  static Completer<void>? _loadingCompleter;

  static Future<void> initialize() async {
    if (kIsWeb) {
      baseUrl = 'http://localhost:3000/user';
    } else if (Platform.isAndroid) {
      // baseUrl = 'http://10.0.2.2:3000/user';
      baseUrl = 'http://192.168.1.2:3000/user';
    } else if (Platform.isIOS) {
      baseUrl = 'http://192.168.1.6:3000/user'; 
    } else {
      baseUrl = 'http://192.168.1.13:3000/user';
    }

    await loadUserData();
  }

  static Future<void> loadUserData() async {
    if (_userData != null) return; // Nếu đã có dữ liệu thì không tải lại

    if (_loadingCompleter == null || _loadingCompleter!.isCompleted) {
      _loadingCompleter = Completer<void>();
      try {
        _userData = await _userDataService.loadUserData();
        _loadingCompleter!.complete();
      } catch (e) {
        _loadingCompleter!.completeError(e);
        logger.e("Error loading user data: $e");
      }
    }

    return _loadingCompleter!.future;
  }

  Future<String> getUserRole(String uid) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/getUserRole/$uid'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        return data['role'] ?? 'user';
      } else {
        throw Exception('Failed to load user role: ${response.statusCode}');
      }
    } catch (e) {
      if (kDebugMode) {
        logger.e('Error fetching user role: $e');
      }
      throw Exception('Failed to load user role: $e');
    }
  }

  Future<List<Map<String, dynamic>>> searchUsers(String query) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/search?query=$query'),
        headers: {
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);

        if (responseData is List) {
          return responseData.cast<Map<String, dynamic>>();
        } else if (responseData is Map<String, dynamic>) {
          return responseData.values.toList().cast<Map<String, dynamic>>();
        } else {
          throw Exception('Invalid response format: Expected a list or map');
        }
      } else {
        final errorData = jsonDecode(response.body);
        throw Exception(errorData['message'] ?? 'Failed to search users');
      }
    } catch (e) {
      if (kDebugMode) {
        logger.e('Error searching users: $e');
      }
      rethrow;
    }
  }

  Future<List<Map<String, dynamic>>> listUsers() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/'),
        headers: {
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);

        if (responseData is Map<String, dynamic>) {
          return responseData.entries.map((entry) {
            final userData = entry.value as Map<String, dynamic>;
            userData['uid'] = entry.key;
            return userData;
          }).toList();
        } else if (responseData is List) {
          return responseData.cast<Map<String, dynamic>>();
        } else {
          throw Exception('Invalid response format: Expected a map or list');
        }
      } else {
        final errorData = jsonDecode(response.body);
        throw Exception(errorData['message'] ?? 'Failed to fetch users');
      }
    } catch (e) {
      if (kDebugMode) {
        logger.e('Error fetching users: $e');
      }
      rethrow;
    }
  }

  Future<bool> uploadAvatar(dynamic imageFile) async {
    try {
      String? token = _userData!['token'];

      var request =
          http.MultipartRequest('POST', Uri.parse('$baseUrl/upload-avatar'));

      request.headers['Authorization'] = 'Bearer $token';

      if (kIsWeb) {
        if (imageFile is! Uint8List) {
          throw ArgumentError('Web image must be Uint8List');
        }

        request.files.add(http.MultipartFile.fromBytes('avatar', imageFile,
            filename: 'avatar.jpg', contentType: MediaType('image', 'jpeg')));
      } else {
        if (imageFile is! File) {
          throw ArgumentError('Mobile image must be File');
        }

        request.files.add(await http.MultipartFile.fromPath(
            'avatar', imageFile.path,
            contentType: MediaType('image', 'jpeg')));
      }

      var response = await request.send();

      if (response.statusCode == 200) {
        var responseBody = await response.stream.bytesToString();
        if (kDebugMode) {
          logger.i('Upload thành công: $responseBody');
        }
        return true;
      } else {
        var errorBody = await response.stream.bytesToString();
        if (kDebugMode) {
          logger.e('Lỗi upload: $errorBody');
        }
        return false;
      }
    } catch (e) {
      if (kDebugMode) {
        logger.e('Lỗi upload ảnh: $e');
      }
      return false;
    }
  }

  Future<bool> uploadAvatarWeb(Uint8List imageBytes, String? fileName) async {
    return await uploadAvatar(imageBytes);
  }

  Future<Map<String, dynamic>> register(String email, String password,
      String username, String displayName) async {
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

  Future<Map<String, dynamic>> verifyCode(
      String email, String verificationCode) async {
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

  Future<Map<String, dynamic>> login(
      String email, String password, String fcmToken) async {
    final url = Uri.parse('$baseUrl/login');

    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'email': email,
          'password': password,
          'fcmToken': fcmToken,
        }),
      );

      logger.d("Response (${response.statusCode}): ${response.body}");

      if (response.statusCode == 200) {
        // Kiểm tra nếu dữ liệu phản hồi có phải JSON hợp lệ không
        try {
          final data = json.decode(response.body);

          if (data is Map<String, dynamic> && data.containsKey('token')) {
            return data;
          } else {
            throw Exception('Login response does not contain token');
          }
        } catch (e) {
          throw Exception(
              'Invalid JSON response from server: ${response.body}');
        }
      } else {
        try {
          final errorData = json.decode(response.body);
          throw Exception(
              'Login failed (${response.statusCode}): ${errorData['message']}');
        } catch (_) {
          throw Exception(
              'Login failed (${response.statusCode}): ${response.body}');
        }
      }
    } on SocketException {
      throw Exception('No internet connection. Please check your network.');
    } on HttpException {
      throw Exception('Server error occurred.');
    } on FormatException {
      throw Exception('Invalid response format. Server might be down.');
    } catch (error) {
      throw Exception('An unexpected error occurred: $error');
    }
  }

  Future<void> saveUserInfo({
    required String uid,
    required String displayName,
    required String email,
    String? photoUrl,
    required String userType,
    String? fcmToken,
    String? role,
    required premium,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/saveUserInfo'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'uid': uid,
          'displayName': displayName,
          'email': email,
          'photoUrl': photoUrl,
          'role': role,
          'userType': userType,
          'fcmToken': fcmToken,
          'premium': premium,
        }),
      );

      if (response.statusCode == 200) {
        if (kDebugMode) {
          logger.i('Thông tin người dùng đã được lưu thành công');
        }
      } else {
        if (kDebugMode) {
          logger.e('Lỗi khi lưu thông tin người dùng: ${response.body}');
        }
      }
    } catch (error) {
      if (kDebugMode) {
        logger.e('Lỗi kết nối: $error');
      }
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

      return {'success': true, 'message': response.data['message']};
    } on DioException catch (e) {
      return _handleError(e);
    }
  }

  Future<Map<String, dynamic>> verifyResetPasswordCode(
      {required String email, required String resetCode}) async {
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

  Future<Map<String, dynamic>> resetPassword(
      {required String userId, required String newPassword}) async {
    try {
      final response = await _dio.post(
        '$baseUrl/reset-password',
        data: {
          'userId': userId,
          'newPassword': newPassword,
        },
      );

      return {'success': true, 'message': response.data['message']};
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

    return {'success': false, 'message': errorMessage};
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

  Future<Map<String, dynamic>> updateUserProfile({
    required String userId,
    required String token,
    String? displayName,
    String? username,
  }) async {
    try {
      var url = Uri.parse('$baseUrl/profile');
      var headers = {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      };
      var body = json.encode({
        'displayName': displayName,
        'username': username,
      });

      var response = await http.put(url, headers: headers, body: body);
      var jsonResponse = json.decode(response.body);

      if (response.statusCode == 200) {
        return {
          'success': true,
          'data': jsonResponse,
        };
      } else {
        return {
          'success': false,
          'message': jsonResponse['message'] ?? 'Cập nhật thông tin thất bại',
        };
      }
    } catch (error) {
      logger.e('Lỗi khi cập nhật thông tin: $error');
      return {
        'success': false,
        'message': 'Đã xảy ra lỗi khi cập nhật thông tin: $error',
      };
    }
  }

  Future<Map<String, dynamic>> sendNotification(List<String> userIds,
      String title, String body, Map<String, dynamic> data) async {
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
    final headers = {'Content-Type': 'application/json'};
    final body = jsonEncode({'uid': uid});

    try {
      final response = await http.post(url, headers: headers, body: body);

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        return {
          'success': true,
          'message': responseData['message'] ?? 'Điểm danh thành công',
          'streak': responseData['streak'] ?? 0,
        };
      } else {
        final errorData = jsonDecode(response.body);
        return {
          'success': false,
          'message': errorData['message'] ?? 'Điểm danh thất bại',
        };
      }
    } catch (e) {
      if (kDebugMode) {
        logger.e("Error in checkIn: $e");
      }
      return {
        'success': false,
        'message': 'Lỗi kết nối: $e',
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
          'message': jsonDecode(response.body)['message'] ??
              'Không lấy được lịch sử điểm danh.',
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
