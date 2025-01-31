import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class SimulatedConversationService {
  static late final String baseUrl;

  static void initialize() {
    if (kIsWeb) {
      baseUrl = 'http://localhost:3012/api/simulated';
    } else if (Platform.isAndroid) {
      baseUrl = 'http://192.168.1.9:3012/api/simulated';
    } else if (Platform.isIOS) {
      baseUrl = 'http://localhost:3012/api/simulated';
    } else {
      baseUrl = 'http://localhost:3012/api/simulated';
    }
  }

  static Future<List<Map<String, dynamic>>> getAllDialogues() async {
    final response = await http.get(Uri.parse('$baseUrl/'));

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = json.decode(response.body);
      return List<Map<String, dynamic>>.from(data.values);
    } else {
      throw Exception('Failed to load dialogues');
    }
  }

  static Future<Map<String, dynamic>> getDialogueById(String dialogueId) async {
    final response = await http.get(Uri.parse('$baseUrl/$dialogueId'));

    if (response.statusCode == 200) {
      return json.decode(response.body)['dialogue'];
    } else {
      throw Exception('Failed to load dialogue');
    }
  }

  static Future<void> saveUserProgress({
    required String userId,
    required String dialogueId,
    required int score,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/save-progress'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({
        'userId': userId,
        'dialogueId': dialogueId,
        'score': score,
      }),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to save progress');
    }
  }

  static Future<void> addDialogue({
    required String dialogueId,
    required String title,
    required Map<String, dynamic> scenes,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({
        'dialogueId': dialogueId,
        'title': title,
        'scenes': scenes,
      }),
    );

    if (response.statusCode != 201) {
      throw Exception('Failed to add dialogue');
    }
  }
}