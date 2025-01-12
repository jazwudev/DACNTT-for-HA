import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class VideoService {
  static late String baseUrl;
  static void initialize() {
    if (kIsWeb) {
      baseUrl = 'http://localhost:3008/api/videos';
    } else if (Platform.isAndroid) {
      // baseUrl = 'http://10.0.2.2:3008/api/videos';
      baseUrl = 'http://192.168.1.14:3008/api/videos';
    } else if (Platform.isIOS) {
      // baseUrl = 'http://localhost:3008/api/videos';
      // baseUrl = 'http://192.168.1.6:3008/api/videos';
      // baseUrl = 'http://192.168.1.13:3008/api/videos';
      baseUrl = 'http://192.168.1.4:3008/api/videos';
    } else {
      baseUrl = 'http://192.168.1.13:3008/api/videos';
    }
  }

  static Future<Map<String, dynamic>> getAudioTopics() async {
    final url = Uri.parse('$baseUrl/audio-topics');

    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        return data;
      } else {
        throw Exception('Failed to load audio topics: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to load audio topics: $e');
    }
  }

  static Future<List<Map<String, dynamic>>> getTranscript(
      String transcriptId) async {
    try {
      final response =
          await http.get(Uri.parse('$baseUrl/transcript/$transcriptId'));

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);

        final List<dynamic> transcriptList = data['transcript'];

        return transcriptList
            .map((item) => {
                  'time': item['time'],
                  'text': item['text'],
                })
            .toList();
      } else if (response.statusCode == 404) {
        throw Exception('Transcript not found');
      } else {
        throw Exception('Failed to load transcript');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  static Future<Map<String, dynamic>> getVideoTopics() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/video-topics'));

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);

        return data['topicData'];
      } else if (response.statusCode == 404) {
        throw Exception('Video topics not found');
      } else {
        throw Exception('Failed to load video topics');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }
}
