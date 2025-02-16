import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class VocabService {
  static late String baseUrl;

  static Future<void> initialize() async {
    // if (kIsWeb) {
    //   baseUrl = 'http://localhost:3000/vocabulary';
    // } else if (Platform.isAndroid) {
    //   bool emulator = await DeviceUtils.isEmulator();
    //   baseUrl = emulator
    //       ? 'http://10.0.2.2:3000/vocabulary'
    //       : 'https://zapapp-nguyenhoanganh411-nguyenhoanganhs-projects.vercel.app/vocabulary';
    // } else if (Platform.isIOS) {
    //   baseUrl = 'http://localhost:3000/vocabulary';
    // } else {
      baseUrl = 'https://zapapp-nguyenhoanganh411-nguyenhoanganhs-projects.vercel.app/vocabulary';
    // }
  }

  static Future<Map<String, dynamic>> getVocabularyByCategory(String category,
      {int limit = 10, String? startAfter}) async {
    try {
      String url = '$baseUrl/category/$category?limit=$limit';
      if (startAfter != null) {
        url += '&startAfter=$startAfter';
      }

      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data;
      } else {
        if (kDebugMode) {
          print('Error: ${response.statusCode} - ${response.body}');
        }
        throw Exception(
            'Failed to load vocabulary. HTTP Status: ${response.statusCode}');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error: $e');
      }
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
