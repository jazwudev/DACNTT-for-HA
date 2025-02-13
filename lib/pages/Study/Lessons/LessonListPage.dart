import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:zap/Api/LessonService.dart';
import 'package:zap/pages/Study/Lessons/LessonDetailPage.dart';
import 'package:zap/pages/Study/Lessons/CreateLessonPage.dart';
import 'package:zap/reusable_card.dart';

class LessonListPage extends StatefulWidget {
  const LessonListPage({super.key});

  @override
  LessonListPageState createState() => LessonListPageState();
}

class LessonListPageState extends State<LessonListPage> {
  bool isLoading = true;
  List<Map<String, dynamic>> lessons = [];

  @override
  void initState() {
    super.initState();
    _fetchLessons();
  }

  Future<void> _fetchLessons() async {
    setState(() {
      isLoading = true;
    });
    try {
      final fetchedLessons = await LessonService().getAllLessons();
      setState(() {
        lessons = List<Map<String, dynamic>>.from(fetchedLessons);
      });
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error fetching lessons: $error')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Color(0xFF1c49ff),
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
                      iconColor: Color(0xFF1c49ff),
                      iconBgColor:
                          Color.fromARGB((0.2 * 255).toInt(), 28, 73, 255),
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
                            const SnackBar(
                                content: Text('Invalid lesson data')),
                          );
                        }
                      },
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Color(0xFF1c49ff),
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
