// ignore_for_file: use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:zap/Api/CourseService.dart';
import 'package:zap/Api/LessonService.dart';
import 'package:zap/pages/Study/Courses/CourseDetailPage.dart';
import 'package:zap/pages/Home/home_page.dart';
import 'package:zap/reusable_card.dart';
import 'package:iconsax/iconsax.dart';

class CourseTabPage extends StatefulWidget {
  const CourseTabPage({super.key});

  @override
  // ignore: library_private_types_in_public_api
  _CourseTabPageState createState() => _CourseTabPageState();
}

class _CourseTabPageState extends State<CourseTabPage> {
  late Future<List> courses;
  late Future<List<dynamic>> lessons;
  final _formKey = GlobalKey<FormState>();

  String courseName = '';
  String courseDescription = '';
  String courseLevel = 'Beginner';
  String coursePrice = 'Free';
  String courseDuration = '30 days';
  List<String> selectedLessons = [];

  @override
  void initState() {
    super.initState();
    courses = CourseService().getAllCourses();
    lessons = LessonService().getAllLessons();
  }

  void _addNewCourse(Map<String, dynamic> courseData) async {
    try {
      await CourseService().createCourse(courseData);
      setState(() {
        courses = CourseService().getAllCourses();
      });

      if (Navigator.canPop(context)) {
        Navigator.of(context).pop();
      } else {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (context) => const HomePage(),
          ),
        );
      }

      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Course added successfully!')));
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Failed to add course: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Color(0xFFf3f3f3),
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Khoá học mới',
                style: TextStyle(
                  fontSize: 18,
                  color: Color(0xff090909),
                  fontWeight: FontWeight.bold,
                ),
              ),
              FutureBuilder<List>(
                future: courses,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  } else if (snapshot.hasError) {
                    return Center(child: Text('Error: ${snapshot.error}'));
                  } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                    return const Center(child: Text('No courses available.'));
                  } else {
                    var courseList = snapshot.data!;
                    return SizedBox(
                      height: MediaQuery.of(context).size.height * 0.7,
                      child: ListView.builder(
                        itemCount: courseList.length,
                        itemBuilder: (context, index) {
                          var course = courseList[index];
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8.0),
                            child: ReusableCard(
                              title: course['title'] ?? 'Untitled Course',
                              subtitle: course['description'] ??
                                  'No description provided',
                              iconData: Iconsax.book,
                              iconColor: Color(0xFF1c49ff),
                              iconBgColor: Color(0xFF1c49ff),
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        CourseDetailPage(course: course),
                                  ),
                                );
                              },
                            ),
                          );
                        },
                      ),
                    );
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
