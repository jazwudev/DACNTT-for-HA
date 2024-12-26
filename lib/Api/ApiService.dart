import 'dart:convert';
import 'dart:io';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';

class ApiService {
  static late String baseUrl;

  static void initialize() {
    if (kIsWeb) {
      baseUrl = 'http://localhost:8080/api';
    } else if (Platform.isAndroid) {
      // baseUrl = 'http://10.0.2.2:8080/api';
      baseUrl = 'http://192.168.1.6:8080/api';
    } else if (Platform.isIOS) {
      // baseUrl = 'http://localhost:8080/api';
      baseUrl = 'http://192.168.1.6:8080/api';
    } else {
      baseUrl =
          'http://192.168.1.6:8080/api'; // Thay <YOUR_COMPUTER_IP> bằng địa chỉ IP của máy tính
    }
  }

// 1. User Management APIs
  Future<Map<String, dynamic>> getUserProfile(String userId) async {
    final response =
        await http.get(Uri.parse('$baseUrl/users/profile/$userId'));

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to load user profile');
    }
  }

  Future<bool> updateUserGoals(Map<String, dynamic> goals) async {
    final response = await http.put(
      Uri.parse('$baseUrl/users/goals'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(goals),
    );
    return response.statusCode == 200;
  }

  Future<Map<String, dynamic>> getUserProgress(String userId) async {
    final response =
        await http.get(Uri.parse('$baseUrl/users/progress/$userId'));

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to load user progress');
    }
  }

  Future<bool> updateUserProgress(Map<String, dynamic> progress) async {
    final response = await http.post(
      Uri.parse('$baseUrl/users/progress'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(progress),
    );
    return response.statusCode == 200;
  }

  // Courses APIs
  Future<dynamic> getCourses() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/courses'));
      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception('Failed to fetch courses');
      }
    } catch (error) {
      throw Exception('Error: $error');
    }
  }

  Future<dynamic> addCourse(Map<String, dynamic> courseData) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/courses/add'),
        headers: {"Content-Type": "application/json"},
        body: json.encode(courseData),
      );

      if (response.statusCode == 201) {
        return json.decode(response.body);
      } else {
        throw Exception('Failed to add course: ${response.body}');
      }
    } catch (error) {
      throw Exception('Error: $error');
    }
  }

  // Personalized Program APIs
  Future<Map<String, dynamic>?> getProgram(String userId) async {
    try {
      final response =
          await http.get(Uri.parse('$baseUrl/personalized-program/$userId'));

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception('Failed to load program');
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<Map<String, dynamic>> createProgram(
      Map<String, dynamic> programData) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/personalized-program'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(programData),
      );

      // In ra toàn bộ body của phản hồi để kiểm tra chi tiết
      print('Response body: ${response.body}');

      if (response.statusCode == 201) {
        return {
          'statusCode': 201,
          'message': 'Program created successfully',
        };
      } else {
        return {
          'statusCode': response.statusCode,
          'message':
              'Failed to create program: ${response.body}', // In thêm thông tin lỗi
        };
      }
    } catch (e) {
      return {
        'statusCode': 500,
        'message': 'Error occurred: $e',
      };
    }
  }

  Future<void> updateProgress(
      String userId, Map<String, dynamic> progressData) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/personalized-program/$userId'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(progressData),
      );

      if (response.statusCode != 200) {
        throw Exception('Failed to update progress');
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<void> deleteProgram(String userId) async {
    try {
      final response =
          await http.delete(Uri.parse('$baseUrl/personalized-program/$userId'));

      if (response.statusCode != 200) {
        throw Exception('Failed to delete program');
      }
    } catch (e) {
      rethrow;
    }
  }

  // 2. Vocabulary Management APIs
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

  Future<List<dynamic>> getVocabulary() async {
    final response = await http.get(Uri.parse('$baseUrl/vocabulary'));

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to load vocabulary');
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

  // Grammar APIs
  Future<dynamic> getGrammarLessons() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/grammar'));
      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception('Failed to fetch grammar lessons');
      }
    } catch (error) {
      throw Exception('Error: $error');
    }
  }

  Future<dynamic> addGrammarLesson(Map<String, dynamic> lessonData) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/grammar'),
        headers: {"Content-Type": "application/json"},
        body: json.encode(lessonData),
      );
      if (response.statusCode == 201) {
        return json.decode(response.body);
      } else {
        throw Exception('Failed to add grammar lesson');
      }
    } catch (error) {
      throw Exception('Error: $error');
    }
  }

  // Test and Evaluation APIs
  Future<dynamic> getTestResults(String userId) async {
    try {
      final response =
          await http.get(Uri.parse('$baseUrl/tests/results/$userId'));
      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception('Failed to fetch test results');
      }
    } catch (error) {
      throw Exception('Error: $error');
    }
  }

  Future<dynamic> submitTest(Map<String, dynamic> testData) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/tests/submit'),
        headers: {"Content-Type": "application/json"},
        body: json.encode(testData),
      );
      if (response.statusCode == 201) {
        return json.decode(response.body);
      } else {
        throw Exception('Failed to submit test');
      }
    } catch (error) {
      throw Exception('Error: $error');
    }
  }

  // Subscription and Payment APIs
  Future<dynamic> getUserSubscription(String userId) async {
    try {
      final response =
          await http.get(Uri.parse('$baseUrl/subscriptions/$userId'));
      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception('Failed to fetch subscription');
      }
    } catch (error) {
      throw Exception('Error: $error');
    }
  }

  Future<dynamic> createSubscription(
      Map<String, dynamic> subscriptionData) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/subscriptions/create'),
        headers: {"Content-Type": "application/json"},
        body: json.encode(subscriptionData),
      );
      if (response.statusCode == 201) {
        return json.decode(response.body);
      } else {
        throw Exception('Failed to create subscription');
      }
    } catch (error) {
      throw Exception('Error: $error');
    }
  }

  Future<dynamic> cancelSubscription(Map<String, dynamic> cancelData) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/subscriptions/cancel'),
        headers: {"Content-Type": "application/json"},
        body: json.encode(cancelData),
      );
      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception('Failed to cancel subscription');
      }
    } catch (error) {
      throw Exception('Error: $error');
    }
  }

  Future<dynamic> createPayment(Map<String, dynamic> paymentData) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/payments/create'),
        headers: {"Content-Type": "application/json"},
        body: json.encode(paymentData),
      );
      if (response.statusCode == 201) {
        return json.decode(response.body);
      } else {
        throw Exception('Failed to create payment');
      }
    } catch (error) {
      throw Exception('Error: $error');
    }
  }

  Future<dynamic> updatePaymentStatus(Map<String, dynamic> statusData) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/payments/update-status'),
        headers: {"Content-Type": "application/json"},
        body: json.encode(statusData),
      );
      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception('Failed to update payment status');
      }
    } catch (error) {
      throw Exception('Error: $error');
    }
  }

  // Tracking Progress and Motivation APIs
  Future<dynamic> getProgressReport(String userId) async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/progress/$userId'));
      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception('Failed to fetch progress report');
      }
    } catch (error) {
      throw Exception('Error: $error');
    }
  }

  Future<dynamic> sendReminder(Map<String, dynamic> reminderData) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/reminders/send'),
        headers: {"Content-Type": "application/json"},
        body: json.encode(reminderData),
      );
      if (response.statusCode == 201) {
        return json.decode(response.body);
      } else {
        throw Exception('Failed to send reminder');
      }
    } catch (error) {
      throw Exception('Error: $error');
    }
  }

  // Lessons APIs
  Future<Map<String, dynamic>?> createLesson(
      Map<String, dynamic> lessonData) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/lessons'),
        headers: {
          'Content-Type': 'application/json',
        },
        body: json.encode(lessonData),
      );

      if (response.statusCode == 201) {
        return json.decode(response.body);
      } else {
        throw Exception('Failed to create lesson: ${response.body}');
      }
    } catch (e) {
      print("Error: $e");
      return null;
    }
  }

  Future<void> updateLesson(
      String lessonId, Map<String, dynamic> lessonData) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/lessons/$lessonId'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(lessonData),
      );

      if (response.statusCode != 200) {
        throw Exception(
            'Failed to update lesson. Status Code: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error updating lesson: $e');
    }
  }

  Future<void> deleteLesson(String lessonId) async {
    try {
      final response =
          await http.delete(Uri.parse('$baseUrl/lessons/$lessonId'));
      if (response.statusCode != 200) {
        throw Exception(
            'Failed to delete lesson. Status Code: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error deleting lesson: $e');
    }
  }

  Future<Map<String, dynamic>> getLessonById(String lessonId) async {
    try {
      User? user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        throw Exception('User not logged in');
      }
      String? token = await user.getIdToken();
      final response =
          await http.get(Uri.parse('$baseUrl/lessons/$lessonId'), headers: {
        'Authorization': 'Bearer $token',
      });
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else if (response.statusCode == 404) {
        throw Exception('Lesson not found');
      } else {
        throw Exception(
            'Failed to fetch lesson. Status Code: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching lesson by ID: $e');
    }
  }

  Future<List<dynamic>> getAllLessons() async {
    try {
      // Lấy token người dùng
      User? user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        throw Exception('User not logged in');
      }
      String? token =
          await user.getIdToken(); // Thay đổi kiểu của token thành String?

      if (token == null) {
        throw Exception('Token is null');
      }

      final response = await http.get(
        Uri.parse('$baseUrl/lessons'),
        headers: {
          'Authorization': 'Bearer $token', // Thêm token vào header
        },
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception(
            'Failed to fetch lessons. Status Code: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching lessons: $e');
    }
  }

  Future<bool> completeLesson(String lessonId) async {
    final response = await http.post(
      Uri.parse('$baseUrl/lessons/$lessonId/complete'),
    );
    return response.statusCode == 200;
  }

  // 4. Flashcard Feature APIs
  Future<List<dynamic>> getFlashcards() async {
    final response = await http.get(Uri.parse('$baseUrl/flashcards'));

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to load flashcards');
    }
  }

  Future<bool> addFlashcard(Map<String, dynamic> newFlashcard) async {
    final response = await http.post(
      Uri.parse('$baseUrl/flashcards'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(newFlashcard),
    );
    return response.statusCode == 201;
  }

  Future<bool> deleteFlashcard(String flashcardId) async {
    final response =
        await http.delete(Uri.parse('$baseUrl/flashcards/$flashcardId'));
    return response.statusCode == 200;
  }

  // 5. Quizzes & Tests APIs
  Future<List<dynamic>> getQuizzes() async {
    final response = await http.get(Uri.parse('$baseUrl/quizzes'));

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to load quizzes');
    }
  }

  Future<Map<String, dynamic>> getQuizById(String quizId) async {
    final response = await http.get(Uri.parse('$baseUrl/quizzes/$quizId'));

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to load quiz');
    }
  }

  Future<bool> submitQuizResults(
      String quizId, Map<String, dynamic> results) async {
    final response = await http.post(
      Uri.parse('$baseUrl/quizzes/$quizId'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(results),
    );
    return response.statusCode == 200;
  }

  // 6. Notifications APIs
  Future<List<Map<String, dynamic>>> getNotifications(String userId) async {
    try {
      final response =
          await http.get(Uri.parse('$baseUrl/notifications/$userId'));
      print(
          'API response status code: ${response.statusCode}'); // Log status code

      if (response.statusCode == 200) {
        return List<Map<String, dynamic>>.from(json.decode(response.body));
      } else {
        throw Exception('Failed to load notifications');
      }
    } catch (e) {
      print('API Error: $e'); // Log error
      rethrow;
    }
  }

  Future<bool> sendNotification(Map<String, dynamic> notification) async {
    final response = await http.post(
      Uri.parse('$baseUrl/notifications'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(notification),
    );
    return response.statusCode == 201;
  }

  Future<bool> deleteNotification(String notificationId) async {
    final response =
        await http.delete(Uri.parse('$baseUrl/notifications/$notificationId'));
    return response.statusCode == 200;
  }

  // 7. Leaderboard APIs
  Future<List<dynamic>> getLeaderboard() async {
    final response = await http.get(Uri.parse('$baseUrl/leaderboard'));

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to load leaderboard');
    }
  }

  Future<bool> updateLeaderboard(Map<String, dynamic> score) async {
    final response = await http.post(
      Uri.parse('$baseUrl/leaderboard'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(score),
    );
    return response.statusCode == 200;
  }

  // 8. Settings APIs
  Future<Map<String, dynamic>> getSettings() async {
    final response = await http.get(Uri.parse('$baseUrl/settings'));

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to load settings');
    }
  }

  Future<bool> updateSettings(Map<String, dynamic> settings) async {
    final response = await http.put(
      Uri.parse('$baseUrl/settings'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(settings),
    );
    return response.statusCode == 200;
  }

  // 9. Feedback & Reports APIs
  Future<bool> sendFeedback(Map<String, dynamic> feedback) async {
    final response = await http.post(
      Uri.parse('$baseUrl/feedback'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(feedback),
    );
    return response.statusCode == 201;
  }

  Future<bool> reportIssue(Map<String, dynamic> report) async {
    final response = await http.post(
      Uri.parse('$baseUrl/reports'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(report),
    );
    return response.statusCode == 201;
  }

  // Fetch listening exercises by level
  Future<List<dynamic>> getListeningExercises() async {
    final response =
        await http.get(Uri.parse('$baseUrl/exercises/listening-exercises'));

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['exercises']; // Trả về danh sách bài tập nghe
    } else {
      throw Exception('Failed to load exercises');
    }
  }

  // Add a new listening exercise fsdafasffdsafsfasdfdasf
  static Future<Map<String, dynamic>> addListeningExercise({
    required File audioFile,
    required String title,
    required String level,
    required String transcript,
    required List<Map<String, dynamic>> questions,
  }) async {
    try {
      final Uri uri = Uri.parse('$baseUrl/exercises/listening-exercises');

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
          await http.get(Uri.parse('$baseUrl/exercises/speaking-exercises'));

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
          .get(Uri.parse('$baseUrl/exercises/speaking-exercises?title=$title'));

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
    final Uri url = Uri.parse('$baseUrl/exercises/speaking-exercises');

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
    final uri = Uri.parse('$baseUrl/exercises/simulated-conversations');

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
    final uri = Uri.parse('$baseUrl/exercises/simulated-conversations');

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
