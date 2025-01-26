import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';

class ExerciseService {
  static late String baseUrl;

  static void initialize() {
    if (kIsWeb) {
      baseUrl = 'http://localhost:3003/api/exercises';
    } else if (Platform.isAndroid) {
      // baseUrl = 'http://10.0.2.2:3003/api/exercises';
      baseUrl = 'http://192.168.1.9:3003/api/exercises';
    } else if (Platform.isIOS) {
      // baseUrl = 'http://localhost:8080/api/users';
      // baseUrl = 'http://192.168.1.6:3004/api/users';
      baseUrl = 'http://192.168.1.246:3004/api/exercises';
      // baseUrl = 'http://192.168.1.6:3003/api/exercises';
    } else {
      baseUrl = 'http://192.168.1.13:3003/api/exercises';
    }
  }

  Future<Map<String, dynamic>> getWritingTopics() async {
    final response = await http.get(Uri.parse('$baseUrl/writing-exercises'));

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to load writing topics');
    }
  }

  Future<List<Map<String, dynamic>>> getGrammarExercises() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/grammar-exercises'));

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        final List<dynamic> exercises = data['exercises'];

        return exercises
            .map((exercise) => exercise as Map<String, dynamic>)
            .toList();
      } else {
        throw Exception('Failed to load exercises: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to load exercises: $e');
    }
  }

  Future<Map<String, dynamic>> analyzeSentiment({
    required String text,
    required String topic,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/analyze-sentiment'),
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'text': text,
          'topic': topic,
        }),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = jsonDecode(response.body);

        if (responseData["evaluation"] == null ||
            responseData["details"] == null) {
          throw Exception("Dữ liệu phân tích không hợp lệ");
        }

        return responseData;
      } else {
        throw Exception('Phân tích bài viết thất bại: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Lỗi kết nối: $e');
    }
  }

  Future<Map<String, dynamic>> evaluateGrammar(String text) async {
    const String apiUrl = "https://api.languagetool.org/v2/check";
    try {
      final response = await http.post(
        Uri.parse(apiUrl),
        headers: {
          'Content-Type': 'application/x-www-form-urlencoded',
        },
        body: {
          'text': text,
          'language': 'en-US',
        },
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = jsonDecode(response.body);

        if (responseData["matches"] == null) {
          throw Exception("Dữ liệu đánh giá ngữ pháp không hợp lệ");
        }

        return responseData;
      } else {
        throw Exception("Failed to evaluate grammar: ${response.statusCode}");
      }
    } catch (e) {
      throw Exception('Lỗi kết nối: $e');
    }
  }

  static Future<Map<String, dynamic>> getReadingExercises() async {
    try {
      final response = await http.get(Uri.parse("$baseUrl/reading-exercises"));

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);

        return data;
      } else {
        print(
            'Failed to load reading exercises. Status code: ${response.statusCode}');
        throw Exception('Failed to load reading exercises');
      }
    } catch (e) {
      print('Error in getReadingExercises: $e');
      throw Exception('Error fetching reading exercises');
    }
  }

  static Future<Map<String, dynamic>> getReadingExerciseById(String id) async {
    try {
      final response =
          await http.get(Uri.parse("$baseUrl/reading-exercises/$id"));

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else if (response.statusCode == 404) {
        throw Exception("Bài reading không tồn tại");
      } else {
        throw Exception("Failed to load reading exercise");
      }
    } catch (e) {
      throw Exception("Error: $e");
    }
  }

  Future<List<Map<String, dynamic>>> getListeningExercises() async {
    try {
      final response =
          await http.get(Uri.parse('$baseUrl/listening-exercises'));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data != null && data is Map<String, dynamic>) {
          final exercises = data['exercises'] ?? data['exercise'];

          if (exercises != null && exercises is List) {
            return List<Map<String, dynamic>>.from(exercises);
          } else {
            throw Exception(
                'Invalid data format: Expected a List under key "exercises" or "exercise"');
          }
        } else {
          throw Exception('Invalid data format: Expected a Map');
        }
      } else {
        throw Exception(
            'Failed to load listening exercises: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to load listening exercises: $e');
    }
  }

  static Future<Map<String, dynamic>> addListeningExercise({
    required File audioFile,
    required String title,
    required String level,
    required String transcript,
    required List<Map<String, dynamic>> questions,
  }) async {
    try {
      final Uri uri = Uri.parse('$baseUrl/listening-exercises');

      var request = http.MultipartRequest('POST', uri);

      request.files.add(
        await http.MultipartFile.fromPath(
          'audioFile',
          audioFile.path,
          contentType: MediaType('audio', 'mpeg'),
        ),
      );

      request.fields['title'] = title;
      request.fields['level'] = level;
      request.fields['transcript'] = transcript;
      request.fields['questions'] = jsonEncode(questions);

      final http.StreamedResponse response = await request.send();

      final responseData = await http.Response.fromStream(response);
      if (kDebugMode) {
        print('Response body: ${responseData.body}');
      }

      if (response.statusCode == 200) {
        return jsonDecode(responseData.body);
      } else {
        throw Exception('Failed to upload listening exercise');
      }
    } catch (error) {
      if (kDebugMode) {
        print('Error in uploadListeningExercise: $error');
      }
      rethrow;
    }
  }

  Future<List<Map<String, dynamic>>> getSpeakingExercises() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/speaking-exercises'));

      if (response.statusCode == 200) {
        List<Map<String, dynamic>> exercises =
            List<Map<String, dynamic>>.from(json.decode(response.body));
        return exercises;
      } else {
        throw Exception('Failed to load speaking exercises');
      }
    } catch (error) {
      throw Exception('Error: $error');
    }
  }

  Future<List<Map<String, dynamic>>> getSpeakingExercisesByTitle(
      String title) async {
    try {
      final response =
          await http.get(Uri.parse('$baseUrl/speaking-exercises?title=$title'));

      if (response.statusCode == 200) {
        List<Map<String, dynamic>> exercises =
            List<Map<String, dynamic>>.from(json.decode(response.body));
        return exercises;
      } else {
        throw Exception('Failed to load speaking exercises');
      }
    } catch (error) {
      throw Exception('Error: $error');
    }
  }

  Future<String> addSpeakingExercise(
      String title, String subtitle, List<String> sampleSentences) async {
    final Uri url = Uri.parse('$baseUrl/speaking-exercises');

    final Map<String, dynamic> body = {
      'title': title,
      'subtitle': subtitle,
      'sample_sentences': sampleSentences,
    };

    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: json.encode(body),
      );

      if (response.statusCode == 201) {
        return 'Speaking exercise added successfully';
      } else {
        throw Exception('Failed to add speaking exercise: ${response.body}');
      }
    } catch (e) {
      throw Exception('Error adding speaking exercise: $e');
    }
  }

  Future<List<Map<String, dynamic>>> getSimulatedConversations() async {
    final uri = Uri.parse('$baseUrl/simulated-conversations');

    try {
      final response = await http.get(uri);

      if (response.statusCode == 200) {
        return List<Map<String, dynamic>>.from(json.decode(response.body));
      } else {
        throw Exception(
            'Failed to fetch simulated conversations: ${response.body}');
      }
    } catch (e) {
      throw Exception('Error fetching simulated conversations: $e');
    }
  }

  Future<void> addSimulatedConversation(
      Map<String, dynamic> conversation) async {
    final uri = Uri.parse('$baseUrl/simulated-conversations');

    try {
      final response = await http.post(
        uri,
        headers: {'Content-Type': 'application/json'},
        body: json.encode(conversation),
      );

      if (response.statusCode != 201) {
        throw Exception(
            'Failed to add simulated conversation: ${response.body}');
      }
    } catch (e) {
      throw Exception('Error adding simulated conversation: $e');
    }
  }
}
