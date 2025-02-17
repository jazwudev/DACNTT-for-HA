import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:zap/Api/config/BaseUrlConfig.dart';

class GameService {
  static late String baseUrl;

  static Future<void> initialize() async {
    baseUrl = BaseUrlConfig.getBaseUrl('game');
  }

  static Future<List<String>> getGameTypes() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/'));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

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
        return data;
      } else {
        throw Exception(
            'Failed to load game type info: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to load game type info: $e');
    }
  }
}
