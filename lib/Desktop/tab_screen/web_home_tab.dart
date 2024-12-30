import 'package:flutter/material.dart';

class WebHomeTab extends StatelessWidget {
  const WebHomeTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      // width: MediaQuery.of(context).size.width*0,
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
                          courseImage:
                              'assets/images/CardCourseImage/CC001.png',
                        ),
                        _CourseCard(
                          courseTitle: 'Dart Programming',
                          courseDescription:
                              'Master Dart language for Flutter development.',
                          courseImage:
                              'assets/images/CardCourseImage/CC001.png',
                        ),
                        _CourseCard(
                          courseTitle: 'Web Development',
                          courseDescription:
                              'Learn web development with modern technologies.',
                          courseImage:
                              'assets/images/CardCourseImage/CC001.png',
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
                child: const Center(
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
    return Container(
      constraints: const BoxConstraints(
        minHeight: 150,
        maxHeight: 200,
      ),
      child: Card(
        margin: const EdgeInsets.symmetric(vertical: 10),
        elevation: 5,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        color: const Color.fromARGB(255, 220, 219, 219),
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Nội dung bên trái
              Expanded(
                flex: 3,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          courseTitle,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          courseDescription,
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[700],
                          ),
                        ),
                      ],
                    ),
                    OutlinedButton(
                      onPressed: () {
                        // Hành động khi bấm nút
                        print('Button clicked for $courseTitle');
                      },
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(
                          color: Color(0xFF1c49ff),
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text(
                        'Details',
                        style: TextStyle(
                          color: Color(0xFF1c49ff),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const Expanded(
                flex: 1,
                child: Text(
                  'Pic',
                  style: TextStyle(
                    color: Colors.blue,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
