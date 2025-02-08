import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class ChatbotService {
  static late final String baseUrl;

  static void initialize() {
    if (kIsWeb) {
      baseUrl = 'http://localhost:3011/api/chatbot';
    } else if (Platform.isAndroid) {
      baseUrl = 'http://192.168.1.13:3011/api/chatbot';
    } else if (Platform.isIOS) {
      baseUrl = 'http://localhost:3011/api/chatbot';
    } else {
      baseUrl = 'http://localhost:3011/api/chatbot';
    }
  }


static Future<Map<String, dynamic>> sendMessage({
    required String message,
    String? preferredLanguage,
    Map<String, dynamic>? context,
  }) async {
    try {
      final body = {
        'message': message,
        'preferredLanguage': preferredLanguage,
        'context': context,
      };

      final response = await http.post(
        Uri.parse(baseUrl),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(body),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        return data;
      } else {
        throw Exception('Failed to load response: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }
}