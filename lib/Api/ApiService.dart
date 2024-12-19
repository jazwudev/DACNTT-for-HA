import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class ApiService {
  static late String baseUrl;
  
static void initialize() {
  if (kIsWeb) {
    baseUrl = 'http://localhost:8080/api'; // Đảm bảo sử dụng đúng URL cho Web
  } else {
    baseUrl = 'http://10.0.2.2:8080/api'; // Đảm bảo sử dụng đúng URL cho Emulator Android
  }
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
  Future<Map<String, dynamic>> createPersonalizedProgram(Map<String, String> programData, {
    required String userId,
    required String level,
    required String goals,
    List<Map<String, dynamic>>? schedule,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/personalized-program'),
        headers: {"Content-Type": "application/json"},
        body: json.encode({
          'userId': userId,
          'level': level,
          'goals': goals,
          'schedule': schedule ?? [],
        }),
      );

      if (response.statusCode == 201) {
        return json.decode(response.body);
      } else {
        throw Exception('Failed to create personalized program: ${response.body}');
      }
    } catch (error) {
      throw Exception('Error creating personalized program: $error');
    }
  }

  Future<Map<String, dynamic>> getPersonalizedProgram(String userId) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/personalized-program/$userId'),
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception('Failed to fetch personalized program: ${response.body}');
      }
    } catch (error) {
      throw Exception('Error fetching personalized program: $error');
    }
  }

  Future<void> updateProgress({
    required String userId,
    required int completedLessons,
    required int totalLessons,
  }) async {
    try {
      final response = await http.patch(
        Uri.parse('$baseUrl/personalized-program/progress/$userId'),
        headers: {"Content-Type": "application/json"},
        body: json.encode({
          'completedLessons': completedLessons,
          'totalLessons': totalLessons,
        }),
      );

      if (response.statusCode != 200) {
        throw Exception('Failed to update progress: ${response.body}');
      }
    } catch (error) {
      throw Exception('Error updating progress: $error');
    }
  }

  Future<void> deletePersonalizedProgram(String userId) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/personalized-program/$userId'),
      );

      if (response.statusCode != 200) {
        throw Exception('Failed to delete personalized program: ${response.body}');
      }
    } catch (error) {
      throw Exception('Error deleting personalized program: $error');
    }
  }

  // Vocabulary APIs
  Future<dynamic> getVocabulary() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/vocabulary'));
      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception('Failed to fetch vocabulary');
      }
    } catch (error) {
      throw Exception('Error: $error');
    }
  }

  Future<dynamic> addVocabulary(Map<String, dynamic> vocabData) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/vocabulary/'),
        headers: {"Content-Type": "application/json"},
        body: json.encode(vocabData),
      );
      if (response.statusCode == 201) {
        return json.decode(response.body);
      } else {
        throw Exception('Failed to add vocabulary');
      }
    } catch (error) {
      throw Exception('Error: $error');
    }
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

  // Listening and Speaking APIs
  Future<dynamic> getListeningExercises() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/listening'));
      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception('Failed to fetch listening exercises');
      }
    } catch (error) {
      throw Exception('Error: $error');
    }
  }

  Future<dynamic> getSpeakingExercises() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/speaking'));
      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception('Failed to fetch speaking exercises');
      }
    } catch (error) {
      throw Exception('Error: $error');
    }
  }

  Future<dynamic> recordSpeech(Map<String, dynamic> speechData) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/speaking/record'),
        headers: {"Content-Type": "application/json"},
        body: json.encode(speechData),
      );
      if (response.statusCode == 201) {
        return json.decode(response.body);
      } else {
        throw Exception('Failed to record speech');
      }
    } catch (error) {
      throw Exception('Error: $error');
    }
  }

  // Reading and Writing APIs
  Future<dynamic> getReadingComprehension() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/reading'));
      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception('Failed to fetch reading comprehension exercises');
      }
    } catch (error) {
      throw Exception('Error: $error');
    }
  }

  Future<dynamic> getWritingExercises() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/writing'));
      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception('Failed to fetch writing exercises');
      }
    } catch (error) {
      throw Exception('Error: $error');
    }
  }

  // Test and Evaluation APIs
  Future<dynamic> getTestResults(String userId) async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/tests/results/$userId'));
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
      final response = await http.get(Uri.parse('$baseUrl/subscriptions/$userId'));
      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception('Failed to fetch subscription');
      }
    } catch (error) {
      throw Exception('Error: $error');
    }
  }

  Future<dynamic> createSubscription(Map<String, dynamic> subscriptionData) async {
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
  Future<Map<String, dynamic>?> createLesson(Map<String, dynamic> lessonData) async {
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

  Future<void> updateLesson(String lessonId, Map<String, dynamic> lessonData) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/lessons/$lessonId'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(lessonData),
      );

      if (response.statusCode != 200) {
        throw Exception('Failed to update lesson. Status Code: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error updating lesson: $e');
    }
  }

  Future<void> deleteLesson(String lessonId) async {
    try {
      final response = await http.delete(Uri.parse('$baseUrl/lessons/$lessonId'));
      if (response.statusCode != 200) {
        throw Exception('Failed to delete lesson. Status Code: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error deleting lesson: $e');
    }
  }

  Future<Map<String, dynamic>> getLessonById(String lessonId) async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/lessons/$lessonId'));
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else if (response.statusCode == 404) {
        throw Exception('Lesson not found');
      } else {
        throw Exception('Failed to fetch lesson. Status Code: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching lesson by ID: $e');
    }
  }

  Future<List<dynamic>> getAllLessons() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/lessons'));
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Failed to fetch lessons. Status Code: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching lessons: $e');
    }
  }

}

