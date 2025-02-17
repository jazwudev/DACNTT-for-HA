import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:zap/Api/config/BaseUrlConfig.dart';

class VideoService {
  static late String baseUrl;

  static Future<void> initialize() async {
    baseUrl = BaseUrlConfig.getBaseUrl('exercise');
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
