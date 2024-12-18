import 'package:flutter/material.dart';
import 'package:my_project/Api/ApiService.dart';
import 'package:my_project/pages/Lessons/LessonDetailPage.dart';
import 'package:my_project/pages/Lessons/CreateLessonPage.dart';

class LessonListPage extends StatefulWidget {
  const LessonListPage({super.key});

  @override
  _LessonListPageState createState() => _LessonListPageState();
}

class _LessonListPageState extends State<LessonListPage> {
  final ApiService apiService = ApiService(); // Khởi tạo instance ApiService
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
      final fetchedLessons = await apiService.getAllLessons(); // Gọi phương thức instance
      setState(() {
        lessons = List<Map<String, dynamic>>.from(fetchedLessons);
      });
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
      await apiService.deleteLesson(lessonId); // Gọi phương thức instance
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Lesson deleted successfully')),
      );
      _fetchLessons(); // Cập nhật danh sách sau khi xóa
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
      appBar: AppBar(title: const Text('Lessons')),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : lessons.isEmpty
              ? const Center(child: Text('No lessons available'))
              : ListView.builder(
                  itemCount: lessons.length,
                  itemBuilder: (context, index) {
                    final lesson = lessons[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(
                          vertical: 8.0, horizontal: 16.0),
                      child: ListTile(
                        title: Text(lesson['title']),
                        subtitle: Text(
                          lesson['content'] ?? '',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  LessonDetailPage(lesson: lesson),
                            ),
                          );
                        },
                        trailing: IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () => _confirmDelete(lesson['id']),
                        ),
                      ),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final createdLesson = await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const CreateLessonPage()),
          );
          if (createdLesson != null) {
            _fetchLessons(); // Cập nhật danh sách sau khi tạo
          }
        },
        child: const Icon(Icons.add),
        tooltip: 'Create New Lesson',
      ),
    );
  }
}
