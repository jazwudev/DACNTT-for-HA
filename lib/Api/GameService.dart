import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class GameService {
  static late String baseUrl;

  static void initialize() {
    if (kIsWeb) {
      baseUrl = 'http://localhost:3005/api/games';
    } else if (Platform.isAndroid) {
      // baseUrl = 'http://10.0.2.2:3005/api/games';
      baseUrl = 'http://192.168.1.13:3005/api/games';
    } else if (Platform.isIOS) {
      baseUrl = 'http://192.168.1.13:3005/api/games';
    } else {
      baseUrl =
          'http://192.168.1.13:3005/api/games';
    }
  }

  static Future<List<String>> getGameTypes() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/'));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (kDebugMode) {
          print('API Response: $data');
        }

        if (data is List) {
          return List<String>.from(data);
        } else if (data is Map<String, dynamic>) {
          return List<String>.from(data.keys);
        } else {
          throw Exception('Invalid data format: Expected a Map or List');
        }
      } else {
        throw Exception('Failed to load game types: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to load game types: $e');
    }
  }

  static Future<Map<String, dynamic>> getGameTypeInfo(String gameType) async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/$gameType'));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (kDebugMode) {
          print('Game Type Info: $data');
        }
        return data;
      } else {
        throw Exception('Failed to load game type info: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to load game type info: $e');
    }
  }
}