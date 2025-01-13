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
      baseUrl = 'http://192.168.1.13:3003/api/exercises';
    } else if (Platform.isIOS) {
     // baseUrl = 'http://localhost:8080/api/users';
      // baseUrl = 'http://192.168.1.6:3004/api/users';
      // baseUrl = 'http://192.168.1.13:3004/api/users';
       baseUrl = 'http://192.168.1.4:3004/api/users';
    } else {
      baseUrl = 'http://192.168.1.13:3003/api/exercises';
    }
  }

  Future<List<String>> getWritingTopics() async {
    final response = await http.get(Uri.parse('$baseUrl/writing-exercises'));

    if (response.statusCode == 200) {
      Map<String, dynamic> data = jsonDecode(response.body);
      List<String> topics = [];
      data.forEach((key, value) {
        topics.add(value.toString());
      });
      return topics;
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

        return exercises.map((exercise) => exercise as Map<String, dynamic>).toList();
      } else {
        throw Exception('Failed to load exercises: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to load exercises: $e');
    }
  }

  Future<Map<String, dynamic>> analyzeSentiment({
    required String text, 
    required String topic
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/analyze-sentiment'),
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'text': text,
          'topic': topic
        }),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Phân tích bài viết thất bại');
      }
    } catch (e) {
      throw Exception('Lỗi kết nối: $e');
    }
  }


  static Future<Map<String, dynamic>> getReadingExercises() async {
    try {
      final response = await http.get(Uri.parse("$baseUrl/reading-exercises"));

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else if (response.statusCode == 404) {
        throw Exception("No exercises found");
      } else {
        throw Exception("Failed to load reading exercises");
      }
    } catch (e) {
      throw Exception("Error: $e");
    }
  }

  static Future<Map<String, dynamic>> getReadingExerciseById(String id) async {
    try {
      final response = await http.get(Uri.parse("$baseUrl/reading-exercises/$id"));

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

  Future<List<dynamic>> getListeningExercises() async {
    final response =
        await http.get(Uri.parse('$baseUrl/listening-exercises'));

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['exercises'];
    } else {
      throw Exception('Failed to load exercises');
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

      // Thêm file âm thanh vào request
      request.files.add(
        await http.MultipartFile.fromPath(
          'audioFile',
          audioFile.path,
          contentType: MediaType('audio', 'mpeg'), // Hoặc loại file phù hợp
        ),
      );

      // Thêm các trường khác
      request.fields['title'] = title;
      request.fields['level'] = level;
      request.fields['transcript'] = transcript;
      request.fields['questions'] = jsonEncode(questions);

      // Gửi request và nhận response
      final http.StreamedResponse response = await request.send();

      // Kiểm tra response
      final responseData = await http.Response.fromStream(response);
      print('Response body: ${responseData.body}'); // Log response body

      if (response.statusCode == 200) {
        return jsonDecode(responseData.body);
      } else {
        throw Exception('Failed to upload listening exercise');
      }
    } catch (error) {
      print('Error in uploadListeningExercise: $error');
      rethrow;
    }
  }

  // Hàm lấy tất cả các bài tập speaking từ API
  Future<List<Map<String, dynamic>>> getSpeakingExercises() async {
    try {
      // Gửi yêu cầu GET đến API
      final response =
          await http.get(Uri.parse('$baseUrl/speaking-exercises'));

      // Kiểm tra mã trạng thái HTTP
      if (response.statusCode == 200) {
        // Nếu thành công, trả về dữ liệu dưới dạng danh sách bài tập
        List<Map<String, dynamic>> exercises =
            List<Map<String, dynamic>>.from(json.decode(response.body));
        return exercises;
      } else {
        // Nếu có lỗi, ném ra ngoại lệ
        throw Exception('Failed to load speaking exercises');
      }
    } catch (error) {
      // Xử lý lỗi
      throw Exception('Error: $error');
    }
  }

  // Nếu bạn muốn lọc theo title, có thể thêm tham số query
  Future<List<Map<String, dynamic>>> getSpeakingExercisesByTitle(
      String title) async {
    try {
      final response = await http
          .get(Uri.parse('$baseUrl/speaking-exercises?title=$title'));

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

  // Add a new speaking exercise
  Future<String> addSpeakingExercise(
      String title, String subtitle, List<String> sampleSentences) async {
    final Uri url = Uri.parse('$baseUrl/speaking-exercises');

    // Tạo dữ liệu body cho request
    final Map<String, dynamic> body = {
      'title': title,
      'subtitle': subtitle,
      'sample_sentences': sampleSentences,
    };

    try {
      // Gửi yêu cầu POST đến API
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: json.encode(body),
      );

      // Kiểm tra mã trạng thái HTTP của phản hồi
      if (response.statusCode == 201) {
        // Trả về thông báo thành công
        return 'Speaking exercise added successfully';
      } else {
        // Trả về thông báo lỗi nếu API trả về lỗi
        throw Exception('Failed to add speaking exercise: ${response.body}');
      }
    } catch (e) {
      // Xử lý lỗi
      throw Exception('Error adding speaking exercise: $e');
    }
  }

  // Fetch simulated conversations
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

  // Add a new simulated conversation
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