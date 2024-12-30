import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:my_project/Api/LessonService.dart';
import 'package:my_project/pages/Lessons/LessonDetailPage.dart';
import 'package:my_project/pages/Lessons/CreateLessonPage.dart';
import 'package:my_project/reusable_card.dart';

class LessonListPage extends StatefulWidget {
  const LessonListPage({super.key});

  @override
  _LessonListPageState createState() => _LessonListPageState();
}

class _LessonListPageState extends State<LessonListPage> {
  bool isLoading = true;
  List<Map<String, dynamic>> lessons = [];

  @override
  void initState() {
    super.initState();
    _fetchLessons();
  }

  // Lấy danh sách bài học từ API
  Future<void> _fetchLessons() async {
    setState(() {
      isLoading = true;
    });
    try {
      final fetchedLessons = await LessonService().getAllLessons();
      if (fetchedLessons is List) {
        setState(() {
          lessons = List<Map<String, dynamic>>.from(fetchedLessons);
        });
      } else {
        throw Exception('Invalid data format');
      }
    } catch (error) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error fetching lessons: $error')),
      );
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  // Xóa bài học
  Future<void> _deleteLesson(String lessonId) async {
    try {
      await LessonService().deleteLesson(lessonId);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Lesson deleted successfully')),
      );
      _fetchLessons();
    } catch (error) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error deleting lesson: $error')),
      );
    }
  }

  // Hiển thị hộp thoại xác nhận xóa
  void _confirmDelete(String lessonId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm Delete'),
        content: const Text('Are you sure you want to delete this lesson?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _deleteLesson(lessonId);
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF1c49ff),
        title: const Text('Lessons', style: TextStyle(color: Colors.white)),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : lessons.isEmpty
              ? const Center(
                  child: Text('No lessons available',
                      style: TextStyle(color: Colors.black)))
              : ListView.builder(
                  itemCount: lessons.length,
                  itemBuilder: (context, index) {
                    final lesson = lessons[index];
                    return ReusableCard(
                      title: lesson['title'],
                      subtitle: lesson['content'] ?? 'No description',
                      iconData: Iconsax.book,
                      iconColor: const Color(0xFF1c49ff),
                      iconBgColor: const Color(0xFF1c49ff).withOpacity(0.2),
                      onTap: () {
                        if (lesson.containsKey('title') &&
                            lesson['exercises'] is List) {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  LessonDetailPage(lessonData: lesson),
                            ),
                          );
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Invalid lesson data')),
                          );
                        }
                      },
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF1c49ff),
        onPressed: () async {
          final createdLesson = await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const CreateLessonPage()),
          );
          if (createdLesson != null) {
            _fetchLessons();
          }
        },
        tooltip: 'Create New Lesson',
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}