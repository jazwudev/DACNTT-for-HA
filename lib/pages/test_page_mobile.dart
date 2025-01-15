// ignore_for_file: use_build_context_synchronously

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:my_project/Api/ExerciseService.dart';
import 'package:my_project/Api/TestService.dart';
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

  Map<String, dynamic>? getRandomExercise(List<Map<String, dynamic>> exercises) {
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
      appBar: AppBar(
        title: const Text('Bài Test'),
        backgroundColor: Colors.blue,
        elevation: 4,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            ElevatedButton(
              onPressed: () => startRandomTest(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text(
                'Bắt đầu bài test ngẫu nhiên',
                style: TextStyle(fontSize: 16, color: Colors.white),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Kết quả thi theo thời gian',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            _isLoadingResults
                ? const CircularProgressIndicator()
                : testResults.isEmpty
                    ? const Text('Không có kết quả nào được tìm thấy.')
                    : ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: testResults.length,
                        itemBuilder: (context, index) {
                          final result = testResults[index];
                          return Card(
                            margin: const EdgeInsets.symmetric(vertical: 8),
                            child: ListTile(
                              title: Text('Điểm: ${result['totalScore']}'),
                              subtitle: Text('Thời gian: ${_formatDateTime(result['date'])}'),
                            ),
                          );
                        },
                      ),
          ],
        ),
      ),
    );
  }
}