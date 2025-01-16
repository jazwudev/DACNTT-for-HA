// ignore_for_file: use_build_context_synchronously

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:my_project/Api/ExerciseService.dart';
import 'package:my_project/Api/TestService.dart';
import 'package:my_project/Api/UserService.dart';
import 'package:my_project/Desktop/tab_screen/Study_Screen/Listening/ListeningExerciseDetailScreen.dart';
import 'package:my_project/Desktop/tab_screen/Study_Screen/Reading/ReadingDetailScreen.dart';
import 'dart:math';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';

class TestPageMobile extends StatefulWidget {
  const TestPageMobile({super.key});

  @override
  State<TestPageMobile> createState() => _TestPageMobileState();
}

class _TestPageMobileState extends State<TestPageMobile> {
  Map<String, dynamic>? tests;
  bool _isLoading = false;
  String _errorMessage = '';
  Map<String, dynamic>? readingExercises;
  List<Map<String, dynamic>> listeningExercises = [];
  List<Map<String, dynamic>> testResults = [];
  bool _isLoadingResults = false;

  @override
  void initState() {
    super.initState();
    fetchReadingExercises();
    _fetchListeningExercises();
    _fetchTestResults();
  }

  String _formatDateTime(String dateTimeString) {
    try {
      final dateTime = DateTime.parse(dateTimeString);
      final formattedDate = DateFormat('HH:mm dd/MM/yyyy').format(dateTime);
      return formattedDate;
    } catch (e) {
      return dateTimeString;
    }
  }

  Future<void> fetchReadingExercises() async {
    try {
      final data = await ExerciseService.getReadingExercises();
      setState(() {
        readingExercises = data;
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
      });
    }
  }

  Future<void> _fetchListeningExercises() async {
    try {
      final response = await ExerciseService().getListeningExercises();
      setState(() {
        listeningExercises = List<Map<String, dynamic>>.from(response);
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'Failed to load listening exercises: $e';
        _isLoading = false;
      });
    }
  }

  Future<void> _fetchTestResults() async {
    String? userId;
    if (kIsWeb) {
      const FlutterSecureStorage secureStorage = FlutterSecureStorage();
      userId = await secureStorage.read(key: 'userId');
    } else {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      userId = prefs.getString('userId');
    }

    setState(() {
      _isLoadingResults = true;
    });

    try {
      final results = await TestService.getTestResults(userId!);
      final List<Map<String, dynamic>> resultList = [];
      results.forEach((key, value) {
        resultList.add({
          'id': key,
          'date': value['date'],
          'totalScore': value['totalScore'],
          'userId': value['userId'],
        });
      });

      setState(() {
        testResults = resultList;
        _isLoadingResults = false;
      });
        } catch (e) {
      setState(() {
        _errorMessage = 'Failed to load test results: $e';
        _isLoadingResults = false;
      });
    }
  }

  void handleCheckIn() async {
    String? uid;
    if (kIsWeb) {
      const FlutterSecureStorage secureStorage = FlutterSecureStorage();
      uid = await secureStorage.read(key: 'userId');
    } else {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      uid = prefs.getString('userId');
    }

    if (uid == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Lỗi: Không tìm thấy thông tin người dùng.')),
      );
      return;
    }

    try {
      final result = await UserService.checkIn(uid);
      final message = result['success']
          ? 'Điểm danh thành công! Chuỗi ngày liên tiếp: ${result['streak']}'
          : 'Lỗi: ${result['message']}';
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Lỗi: $e')),
      );
    }
  }

  Map<String, dynamic>? getRandomExercise(
      List<Map<String, dynamic>> exercises) {
    if (exercises.isEmpty) return null;
    final random = Random();
    return exercises[random.nextInt(exercises.length)];
  }

  void startRandomTest(BuildContext context) async {
  if (listeningExercises.isEmpty || readingExercises == null || readingExercises!.isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Không có đủ bài tập để tạo bài test')),
    );
    return;
  }

  final randomListening = getRandomExercise(listeningExercises);
  final randomReadingKey = readingExercises!.keys.elementAt(Random().nextInt(readingExercises!.length));
  final randomReading = readingExercises![randomReadingKey];

  if (randomListening == null || randomReading == null) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Không có đủ bài tập để tạo bài test')),
    );
    return;
  }

  final listeningScore = await Navigator.push(
    context,
    MaterialPageRoute(
      builder: (context) => ListeningExerciseDetailScreen(
        exercise: randomListening,
        isTest: true,
        onTestCompleted: (int score) {
          return score;
        },
      ),
    ),
  );

  if (listeningScore != null) {
    final readingScore = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ReadingDetailScreen(
          reading: randomReading,
          isTest: true,
          onTestCompleted: (int score) {
            return score;
          },
        ),
      ),
    );

    if (readingScore != null) {
      final totalScore = listeningScore + readingScore;

      try {
        await TestService().saveTestResult(totalScore);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Kết quả bài test đã được lưu thành công!')),
        );

        handleCheckIn();

        _fetchTestResults();
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Lỗi khi lưu kết quả: $e')),
        );
      }
    }
  }
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: const Color(0xFFfdfdfd),
        shape: const Border(
          bottom: BorderSide(
            color: Color(0xeff4e4e3),
            width: 1,
          ),
        ),
        title: const Text(
          'Bài Test',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black87),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),
      body: Center(
        child: Container(
          width: 800,
          padding: const EdgeInsets.all(16.0),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: ElevatedButton(
                    onPressed: () => startRandomTest(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: const Text(
                      'Bắt đầu bài test ngẫu nhiên',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Kết quả thi theo thời gian',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                _isLoadingResults
                    ? const Center(child: CircularProgressIndicator())
                    : testResults.isEmpty
                        ? const Center(
                            child: Text('Không có kết quả nào được tìm thấy.'),
                          )
                        : ListView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: testResults.length,
                            itemBuilder: (context, index) {
                              final result = testResults[index];
                              return Card(
                                color: Colors.white,
                                margin: const EdgeInsets.symmetric(vertical: 8),
                                elevation: 4,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: ListTile(
                                  leading: const Icon(
                                    FontAwesomeIcons.checkCircle,
                                    color: Colors.green,
                                  ),
                                  title: Text(
                                    'Điểm: ${result['totalScore']}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                  ),
                                  subtitle: Text(
                                    'Thời gian: ${_formatDateTime(result['date'])}',
                                    style: const TextStyle(
                                      fontSize: 14,
                                      color: Colors.grey,
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
