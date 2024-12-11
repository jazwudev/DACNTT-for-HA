import 'package:flutter/material.dart';
import 'package:my_project/Api/ApiService.dart';
import 'package:my_project/pages/Lessons/LessonDetailPage.dart';
import 'package:my_project/pages/Lessons/CreateLessonPage.dart'; // Import trang CreateLessonPage

class LessonListPage extends StatefulWidget {
  const LessonListPage({super.key});

  @override
  // ignore: library_private_types_in_public_api
  _LessonListPageState createState() => _LessonListPageState();
}

class _LessonListPageState extends State<LessonListPage> {
  final ApiService apiService = ApiService();
  bool isLoading = true;
  List<Map<String, dynamic>> lessons = [];

  @override
  void initState() {
    super.initState();
    _fetchLessons();
  }

  // Sử dụng API getAllLessons để lấy danh sách tất cả bài học
  Future<void> _fetchLessons() async {
    try {
      final fetchedLessons = await apiService.getAllLessons(); // Sử dụng API getAllLessons
      setState(() {
        lessons = fetchedLessons;
        isLoading = false;
      });
    } catch (error) {
      setState(() {
        isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error fetching lessons: $error')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Lessons')),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              itemCount: lessons.length,
              itemBuilder: (context, index) {
                final lesson = lessons[index];
                return ListTile(
                  title: Text(lesson['title']),
                  subtitle: Text(lesson['content']),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => LessonDetailPage(lesson: lesson),
                      ),
                    );
                  },
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const CreateLessonPage()),
          );
        },
        child: const Icon(Icons.add),
        tooltip: 'Create New Lesson',
      ),
    );
  }
}
