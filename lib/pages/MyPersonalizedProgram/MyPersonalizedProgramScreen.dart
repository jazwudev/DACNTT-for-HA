import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:my_project/Api/ApiService.dart';

class MyPersonalizedProgramScreen extends StatefulWidget {
  const MyPersonalizedProgramScreen({super.key});

  @override
  // ignore: library_private_types_in_public_api
  _MyPersonalizedProgramScreenState createState() => _MyPersonalizedProgramScreenState();
}

class _MyPersonalizedProgramScreenState extends State<MyPersonalizedProgramScreen> {
  late ApiService apiService;
  Map<String, dynamic> userProfile = {};
  Map<String, dynamic> userProgress = {};
  List<dynamic> vocabulary = [];
  List<dynamic> lessons = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    apiService = ApiService();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    try {
      final profile = await apiService.getUserProfile('user123');
      final progress = await apiService.getUserProgress('user123');
      // final vocab = await apiService.getVocabulary();
      final lessonList = await apiService.getAllLessons();

      setState(() {
        userProfile = profile;
        userProgress = progress;
        // vocabulary = vocab;
        lessons = lessonList;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        isLoading = false;
      });
      if (kDebugMode) {
        print('Error loading user data: $e');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Personalized Program'),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'User Profile',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        Text('Name: ${userProfile['name']}'),
                        Text('Email: ${userProfile['email']}'),
                      ],
                    ),
                  ),

                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Your Progress',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        Text('Completed Lessons: ${userProgress['completedLessons']}'),
                        Text('Completed Flashcards: ${userProgress['completedFlashcards']}'),
                      ],
                    ),
                  ),

                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Your Vocabulary',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        ...vocabulary.map((word) {
                          return ListTile(
                            title: Text(word['word']),
                            subtitle: Text(word['meaning']),
                          );
                        }),
                      ],
                    ),
                  ),

                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Your Lessons',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        ...lessons.map((lesson) {
                          return ListTile(
                            title: Text(lesson['title']),
                            subtitle: Text('Status: ${lesson['status']}'),
                            trailing: IconButton(
                              icon: const Icon(Icons.check),
                              onPressed: () async {
                                await apiService.completeLesson(lesson['id']);
                              },
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
