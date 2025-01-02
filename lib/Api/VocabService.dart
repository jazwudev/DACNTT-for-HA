import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class VocabService {
  static late String baseUrl;

  static void initialize() {
    if (kIsWeb) {
      baseUrl = 'http://localhost:3001/api/vocabulary';
    } else if (Platform.isAndroid) {
      // baseUrl = 'http://10.0.2.2:3001/api/vocabulary';
      baseUrl = 'http://192.168.1.3:3001/api/vocabulary';
    } else if (Platform.isIOS) {
      // baseUrl = 'http://localhost:8080/api/users';
      // baseUrl = 'http://192.168.1.6:3004/api/users';
      baseUrl = 'http://192.168.1.4:3004/api/users';
    } else {
      baseUrl = 'http://192.168.1.6:3001/api/vocabulary';
    }
  }

  static Future<Map<String, dynamic>> getVocabularyByCategory(String category,
      {int limit = 10, String? startAfter}) async {
    try {
      // Tạo URL với query parameters
      String url = '$baseUrl/category/$category?limit=$limit';
      if (startAfter != null) {
        url += '&startAfter=$startAfter';
      }

      // Gửi GET request
      final response = await http.get(Uri.parse(url));

      // Kiểm tra nếu phản hồi thành công
      if (response.statusCode == 200) {
        // Phân tích dữ liệu JSON
        final data = json.decode(response.body);
        return data;
      } else {
        // Nếu không thành công, trả về thông báo lỗi
        print('Error: ${response.statusCode} - ${response.body}');
        throw Exception(
            'Failed to load vocabulary. HTTP Status: ${response.statusCode}');
      }
    } catch (e) {
      // In chi tiết lỗi khi có exception
      print('Error: $e');
      throw Exception('Error fetching vocabulary data: $e');
    }
  }

  Future<Map<String, dynamic>> getVocabulary(int page, int limit) async {
    final response =
        await http.get(Uri.parse('$baseUrl?page=$page&limit=$limit'));

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = json.decode(response.body);

      return {
        'categories': List<String>.from(data['categories']),
        'hasMore': data['hasMore']
      };
    } else {
      throw Exception('Failed to load vocabulary');
    }
  }

  static Future<List<Map<String, dynamic>>> fetchWordDetail(String url) async {
    final response = await http.get(Uri.parse(url));

    if (response.statusCode == 200) {
      // Parse the JSON response as List of Maps
      return List<Map<String, dynamic>>.from(json.decode(response.body));
    } else {
      throw Exception('Failed to load word detail');
    }
  }

  Future<List<Map<String, dynamic>>> getUserVocabulary(String userId) async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/vocabulary/$userId'));

      if (response.statusCode == 200) {
        return List<Map<String, dynamic>>.from(json.decode(response.body));
      } else {
        throw Exception('Failed to load vocabulary');
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<void> addUserVocabulary(
      String userId, Map<String, dynamic> wordData) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/vocabulary/$userId'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(wordData),
      );

      if (response.statusCode != 200) {
        throw Exception('Failed to add vocabulary');
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<void> updateUserVocabulary(
      String userId, String wordId, Map<String, dynamic> wordData) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/vocabulary/$userId/$wordId'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(wordData),
      );

      if (response.statusCode != 200) {
        throw Exception('Failed to update vocabulary');
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<void> deleteUserVocabulary(String userId, String wordId) async {
    try {
      final response =
          await http.delete(Uri.parse('$baseUrl/vocabulary/$userId/$wordId'));

      if (response.statusCode != 200) {
        throw Exception('Failed to delete vocabulary');
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<bool> addVocabulary(Map<String, dynamic> newWord) async {
    final response = await http.post(
      Uri.parse('$baseUrl/vocabulary'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(newWord),
    );
    return response.statusCode == 201;
  }

  Future<bool> deleteVocabulary(String wordId) async {
    final response =
        await http.delete(Uri.parse('$baseUrl/vocabulary/$wordId'));
    return response.statusCode == 200;
  }
}
