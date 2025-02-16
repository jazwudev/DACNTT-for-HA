import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class ChatBotResponse {
  final String status;
  final String text;
  final String sessionId;
  final bool fallback;
  final String? error;

  ChatBotResponse({
    required this.status,
    required this.text,
    required this.sessionId,
    this.fallback = false,
    this.error,
  });

  factory ChatBotResponse.fromJson(Map<String, dynamic> json) {
    return ChatBotResponse(
      status: json['status'] ?? '',
      text: json['response']['text'] ?? '',
      sessionId: json['sessionId'] ?? '',
      fallback: json['response']['fallback'] ?? false,
      error: json['response']['error'],
    );
  }
}

class ChatbotService {
  static late String baseUrl;

  static Future<void> initialize() async {
    if (kIsWeb) {
      baseUrl = 'http://localhost:3000/chatbot';
    } else if (Platform.isAndroid) {
      // baseUrl = 'http://10.0.2.2:3000/chatbot';
      baseUrl = 'http://192.168.1.2:3000/chatbot';
    } else if (Platform.isIOS) {
      // baseUrl = 'http://192.168.100.85:3000/chatbot';
      baseUrl = 'http://192.168.1.6:3000/chatbot';
    } else {
      baseUrl = 'http://192.168.1.13:3000/chatbot';
    }
  }

  Future<ChatBotResponse> sendMessage(String message,
      {String? sessionId}) async {
    final url = Uri.parse(baseUrl);

    final headers = <String, String>{
      'Content-Type': 'application/json',
      if (sessionId != null) 'x-session-id': sessionId,
    };

    final body = json.encode({'message': message});

    try {
      final response = await http.post(url, headers: headers, body: body);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return ChatBotResponse.fromJson(data);
      } else {
        throw Exception('Failed to get response: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error sending message: $e');
    }
  }
}
