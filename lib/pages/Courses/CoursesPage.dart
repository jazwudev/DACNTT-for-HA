import 'package:flutter/material.dart';
import 'package:my_project/Api/ApiService.dart';
import 'package:my_project/pages/Courses/CourseDetailPage.dart'; // Import trang CourseDetailPage

class CoursesPage extends StatefulWidget {
  const CoursesPage({super.key});

  @override
  _CoursesPageState createState() => _CoursesPageState();
}

class _CoursesPageState extends State<CoursesPage> {
  late Future<dynamic> courses;

  @override
  void initState() {
    super.initState();
    ApiService.initialize();
    courses = ApiService().getCourses(); // Lấy danh sách khóa học từ API
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Courses'),
      ),
      body: FutureBuilder<dynamic>(
        future: courses,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          if (snapshot.hasData) {
            var coursesData = snapshot.data as List;
            return ListView.builder(
              itemCount: coursesData.length,
              itemBuilder: (context, index) {
                return ListTile(
                  title: Text(coursesData[index]['name']),
                  subtitle: Text(coursesData[index]['description']),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => CourseDetailPage(course: coursesData[index]),
                      ),
                    );
                  },
                );
              },
            );
          }
          return const Center(child: Text('No courses available.'));
        },
      ),
    );
  }
}
