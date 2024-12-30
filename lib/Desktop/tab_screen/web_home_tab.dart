import 'package:flutter/material.dart';
import 'package:my_project/Desktop/widgets/CustomCard.dart';
import 'package:my_project/Desktop/widgets/InforContainer.dart';

class WebHomeTab extends StatelessWidget {
  const WebHomeTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        child: Row(
          children: [
            Expanded(
              flex: 1,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Danh sách',
                    style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xff4f4f4f)),
                  ),
                  Divider(),
                  Expanded(
                    child: ListView(
                      children: [
                        CourseCard(
                          courseTitle: 'Phần 1',
                          courseDescription:
                              'Learn how to build beautiful apps with Flutter.',
                          courseImage:
                              'assets/images/CardCourseImage/CC001.png',
                        ),
                        CourseCard(
                          courseTitle: 'Phần 2',
                          courseDescription:
                              'Master Dart language for Flutter development.',
                          courseImage:
                              'assets/images/CardCourseImage/CC001.png',
                        ),
                        CourseCard(
                          courseTitle: 'Phần 3',
                          courseDescription:
                              'Learn web development with modern technologies.',
                          courseImage:
                              'assets/images/CardCourseImage/CC001.png',
                        ),
                        CourseCard(
                          courseTitle: 'Phần 4',
                          courseDescription:
                              'Learn web development with modern technologies.',
                          courseImage:
                              'assets/images/CardCourseImage/CC001.png',
                        ),
                        CourseCard(
                          courseTitle: 'Phần 5',
                          courseDescription:
                              'Learn web development with modern technologies.',
                          courseImage:
                              'assets/images/CardCourseImage/CC001.png',
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              flex: 2, // Phân chia không gian hợp lý
              child: Column(
                children: [
                  InforContainer(
                    title: 'Title',
                    buttonText: 'Xem thêm',
                    imagePath: 'assets/images/cardcourseimage/CC001.png',
                    description:
                        'Hoàn thành một bài học để tham gia bảng xếp hạng tuần này và thi đua với những người học khác',
                    onButtonPressed: () {
                      print('Button pressed');
                    },
                  ),
                  InforContainer(
                    title: 'Title',
                    buttonText: 'Xem thêm',
                    imagePath: 'assets/images/cardcourseimage/CC001.png',
                    description:
                        'Hoàn thành một bài học để tham gia bảng xếp hạng tuần này và thi đua với những người học khác',
                    onButtonPressed: () {
                      print('Button pressed');
                    },
                  ),
                  InforContainer(
                    title: 'Title',
                    buttonText: 'Xem thêm',
                    imagePath: 'assets/images/cardcourseimage/CC001.png',
                    description:
                        'Hoàn thành một bài học để tham gia bảng xếp hạng tuần này và thi đua với những người học khác',
                    onButtonPressed: () {
                      print('Button pressed');
                    },
                  ),
                  InforContainer(
                    title: 'Title',
                    buttonText: 'Xem thêm',
                    imagePath: 'assets/images/cardcourseimage/CC001.png',
                    description:
                        'Hoàn thành một bài học để tham gia bảng xếp hạng tuần này và thi đua với những người học khác',
                    onButtonPressed: () {
                      print('Button pressed');
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
