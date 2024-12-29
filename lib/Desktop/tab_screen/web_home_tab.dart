import 'package:flutter/material.dart';

class WebHomeTab extends StatelessWidget {
  const WebHomeTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      child: Center(
        child: Row(
          children: [
            Expanded(
              flex: 2,
              child: Container(
                decoration: BoxDecoration(
                  border: Border(
                    left: BorderSide(
                      color: Colors.black.withOpacity(0.1), 
                      width: 1.0, 
                    ),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Center(
                    child: ListView(
                      children: [
                        _CourseCard(
                          courseTitle: 'Flutter Development',
                          courseDescription:
                              'Learn how to build beautiful apps with Flutter.',
                          courseImage: 'assets/images/CardCourseImage/CC001.png',
                        ),
                        _CourseCard(
                          courseTitle: 'Dart Programming',
                          courseDescription:
                              'Master Dart language for Flutter development.',
                          courseImage: 'assets/images/CardCourseImage/CC001.png',
                        ),
                        _CourseCard(
                          courseTitle: 'Web Development',
                          courseDescription:
                              'Learn web development with modern technologies.',
                          courseImage: 'assets/images/CardCourseImage/CC001.png',
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            // Phần bên phải
            Expanded(
              flex: 1,
              child: Container(
                color: Colors.black,
                child: Center(
                  child: Text(
                    'Phần Phải',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Widget _CourseCard
  Widget _CourseCard({
    required String courseTitle,
    required String courseDescription,
    required String courseImage,
  }) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 10),
      elevation: 5,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      courseTitle,
                      style: TextStyle(
                        fontSize: 14,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      courseDescription,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[700],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          ClipRRect(
            borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
            child: Image.asset(
              courseImage,
              width: 100,
            height: 100,
            ),
          ),
        ],
      ),
    );
  }
}
