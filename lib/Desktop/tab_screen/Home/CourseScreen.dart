// ignore: file_names
import 'package:flutter/material.dart';
import 'package:my_project/Desktop/widgets/CustomCard.dart';
import 'package:my_project/Desktop/widgets/InforContainer.dart';

class CourseScreen extends StatelessWidget {
  final Future<List<dynamic>> courses;
  final Function(Map<String, dynamic>) onCourseTap;

  const CourseScreen({
    super.key,
    required this.courses,
    required this.onCourseTap,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Padding(
        padding: const EdgeInsets.all(0.0),
        child: Row(
          children: [
            Expanded(
              flex: 2,
              child: Container(
                decoration: const BoxDecoration(
                  color: Colors.white,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.all(32),
                      child: Text(
                        'Danh sách khóa học',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Color(0xffafafaf),
                        ),
                      ),
                    ),
                    Expanded(
                      child: FutureBuilder<List<dynamic>>(
                        future: courses,
                        builder: (context, snapshot) {
                          if (snapshot.connectionState ==
                              ConnectionState.waiting) {
                            return const Center(
                                child: CircularProgressIndicator());
                          } else if (snapshot.hasError) {
                            return Center(
                                child: Text('Error: ${snapshot.error}'));
                          } else if (!snapshot.hasData ||
                              snapshot.data!.isEmpty) {
                            return const Center(
                                child: Text('No courses available.'));
                          } else {
                            var courseList = snapshot.data!;
                            return ListView.builder(
                              itemCount: courseList.length,
                              itemBuilder: (context, index) {
                                var course = courseList[index];
                                return Padding(
                                  padding: const EdgeInsets.all(32),
                                  child: CourseCard(
                                    courseTitle: course['title'] ??
                                        'Khóa học không có tên',
                                    courseDescription: course['description'] ??
                                        'Không có mô tả',
                                    onTap: () => onCourseTap(course),
                                  ),
                                );
                              },
                            );
                          }
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              flex: 1,
              child: Padding(
                padding: const EdgeInsets.only(left: 16.0, right: 32, top: 16),
                child: Column(
                  children: [
                    InforContainer(
                      title: 'Title',
                      buttonText: 'Xem thêm',
                      imagePath: 'assets/images/cardcourseimage/CC001.png',
                      description:
                          'Hoàn thành một bài học để tham gia bảng xếp hạng tuần này và thi đua với những người học khác',
                      onButtonPressed: () {},
                    ),
                    const SizedBox(height: 20),
                    InforContainer(
                      title: 'Title',
                      buttonText: 'Xem thêm',
                      imagePath: 'assets/images/cardcourseimage/CC001.png',
                      description:
                          'Hoàn thành một bài học để tham gia bảng xếp hạng tuần này và thi đua với những người học khác',
                      onButtonPressed: () {},
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
