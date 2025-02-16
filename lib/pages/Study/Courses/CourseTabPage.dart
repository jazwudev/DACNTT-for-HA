// ignore_for_file: use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:zap/Api/CourseService.dart';
import 'package:zap/Api/LessonService.dart';
import 'package:zap/pages/Study/Courses/CourseDetailPage.dart';
import 'package:zap/reusable_card.dart';
import 'package:iconsax/iconsax.dart';

class CourseTabPage extends StatefulWidget {
  final String? userId;
  const CourseTabPage({super.key, required this.userId});

  @override
  CourseTabPageState createState() => CourseTabPageState();
}

class CourseTabPageState extends State<CourseTabPage> {
  late Future<List> courses;
  late Future<List<dynamic>> lessons;

  @override
  void initState() {
    super.initState();
    courses = CourseService().getAllCourses();
    lessons = LessonService().getAllLessons();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFf3f3f3),
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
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
                    return ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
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
                            iconColor: const Color(0xFF1c49ff),
                            iconBgColor: const Color(0xFF1c49ff),
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => CourseDetailPage(
                                    course: course,
                                    userId: widget.userId,
                                  ),
                                ),
                              );
                            },
                          ),
                        );
                      },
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
