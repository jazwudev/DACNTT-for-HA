// ignore_for_file: use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:my_project/Api/CourseService.dart';
import 'package:my_project/Api/LessonService.dart';
import 'package:my_project/pages/Study/Courses/AddCourseDialog.dart';
import 'package:my_project/pages/Study/Courses/CourseDetailPage.dart';
import 'package:my_project/pages/Home/home_page.dart';
import 'package:my_project/reusable_card.dart';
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
        const SnackBar(content: Text('Course added successfully!'))
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to add course: $e'))
      );
    }
  }

  void _showAddCourseDialog() {
    showDialog(
      context: context,
      builder: (context) => AddCourseDialog(
        lessons: lessons,
        formKey: _formKey,
        onAddCourse: (name, desc, level, price, duration, selectedLessons) {
          Map<String, dynamic> courseData = {
            'title': name.isNotEmpty ? name : 'Untitled Course',
            'description': desc.isNotEmpty ? desc : 'No description provided',
            'level': level.isNotEmpty ? level : 'Beginner',
            'price': price.isNotEmpty ? price : 'Free',
            'duration': duration.isNotEmpty ? duration : '30 days',
            'lessons': selectedLessons.map((lessonDocId) => {'lessonId': lessonDocId}).toList(),
          };

          _addNewCourse(courseData);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFf3f3f3),
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Khoá học đã hoàn thành',
                    style: TextStyle(
                      fontSize: 18,
                      color: Color(0xff090909),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(
                      Iconsax.add_circle,
                      color: Color(0xFF1c49ff),
                    ),
                    onPressed: _showAddCourseDialog,
                    tooltip: 'Add New Course',
                  ),
                ],
              ),
              const SizedBox(height: 10),
              ReusableCard(
                title: 'Trời se lạnh.',
                subtitle: "It's chilly.",
                iconData: Iconsax.profile_circle,
                iconColor: Colors.orange,
                iconBgColor: Colors.orange,
                onTap: () {},
              ),
              const SizedBox(height: 20),
              const Padding(
                padding: EdgeInsets.only(left: 16.0),
                child: Text(
                  'Khoá học mới',
                  style: TextStyle(
                    fontSize: 18,
                    color: Color(0xff090909),
                    fontWeight: FontWeight.bold,
                  ),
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
                      height: MediaQuery.of(context).size.height * 0.5,
                      child: ListView.builder(
                        itemCount: courseList.length,
                        itemBuilder: (context, index) {
                          var course = courseList[index];
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8.0),
                            child: ReusableCard(
                              title: course['title'] ?? 'Untitled Course',
                              subtitle: course['description'] ?? 'No description provided',
                              iconData: Iconsax.book,
                              iconColor: const Color(0xFF1c49ff),
                              iconBgColor: const Color(0xFF1c49ff),
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => CourseDetailPage(course: course),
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
