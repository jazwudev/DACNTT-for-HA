import 'package:flutter/material.dart';
import 'package:my_project/pages/study/GrammarDetailPage.dart';
import 'package:my_project/api/GrammarApi.dart'; // Đảm bảo bạn import đúng GrammarApi

class GrammarLessonPage extends StatefulWidget {
  const GrammarLessonPage({super.key});

  @override
  State<GrammarLessonPage> createState() => _GrammarLessonPageState();
}

class _GrammarLessonPageState extends State<GrammarLessonPage> {
final List<Map<String, dynamic>> defaultLessons = [
 
];

  @override
  void initState() {
    super.initState();
    GrammarApi.initialize();
  }

  Future<void> autoAddLessons() async {
    final success = await GrammarApi.autoAddLessonsFromFrontend(defaultLessons);
    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Default lessons added successfully to Firestore')),
      );
      fetchLessons(); // Làm mới danh sách bài học
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to add lessons to Firestore')),
      );
    }
  }

  Future<void> fetchLessons() async {
    // Cập nhật lại danh sách bài học từ Firestore hoặc API sau khi thêm thành công
    setState(() {
      // Đảm bảo dữ liệu mới được tải lại từ Firestore hoặc API
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Grammar Lessons'),
        actions: [
          IconButton(
            icon: const Icon(Icons.auto_fix_high),
            onPressed: autoAddLessons, // Gọi hàm autoAddLessons
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: FutureBuilder<List<Map<String, dynamic>>>( 
          future: GrammarApi.getAllLessons(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            } else if (snapshot.hasError) {
              return Center(child: Text('Error: ${snapshot.error}'));
            } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
              return Center(child: Text('No lessons found.'));
            } else {
              final lessons = snapshot.data!;
              return ListView.builder(
                itemCount: lessons.length,
                itemBuilder: (context, index) {
                  final lesson = lessons[index];
                  return ListTile(
                    title: Text(lesson['title']),
                    onTap: () {
                      // Điều hướng đến trang chi tiết của bài học
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => GrammarDetailPage(lessonId: lesson['id']),
                        ),
                      );
                    },
                  );
                },
              );
            }
          },
        ),
      ),
    );
  }
}
