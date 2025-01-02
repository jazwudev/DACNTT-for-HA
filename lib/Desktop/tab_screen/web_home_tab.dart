import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:my_project/Desktop/widgets/CustomCard.dart';
import 'package:my_project/Desktop/widgets/InforContainer.dart';
import 'package:my_project/Desktop/widgets/WordButton.dart';

class WebHomeTab extends StatefulWidget {
  const WebHomeTab({super.key});

  @override
  State<WebHomeTab> createState() => _WebHomeTabState();
}

class _WebHomeTabState extends State<WebHomeTab> {
  String _current = 'home';

  @override
  Widget build(BuildContext context) {
    double width = MediaQuery.of(context).size.width;

    return Scaffold(
      body: _current == 'home'
          ? _buildHomeScreen(width)
          : _buildVocabListScreen(width),
    );
  }

  Widget _buildHomeScreen(double width) {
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
                  border: Border(
                    left: BorderSide(color: Color(0xffe5e5e5), width: 2.0),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding:
                          EdgeInsets.only(left: 128.0, top: 32.0, bottom: 16),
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
                      child: SingleChildScrollView(
                        child: ListView.builder(
                          itemCount: 5,
                          itemBuilder: (context, index) {
                            return Padding(
                              padding: const EdgeInsets.only(
                                  left: 128.0, top: 16, right: 32),
                              child: CourseCard(
                                courseTitle: 'Phần 3',
                                courseDescription:
                                    'Learn web development with modern technologies.',
                                courseImage:
                                    'assets/images/CardCourseImage/CC001.png',
                                onTap: () => setState(() => _current = 'vocab'),
                              ),
                            );
                          },
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                        ),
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
                      onButtonPressed: () {
                        print('Button pressed');
                      },
                    ),
                    const SizedBox(height: 20),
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
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVocabListScreen(double formWidth) {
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
                  border: Border(
                    left: BorderSide(color: Color(0xffe5e5e5), width: 2.0),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Padding(
                        padding: const EdgeInsets.only(
                            left: 128.0, top: 32.0, bottom: 16),
                        child: Row(
                          children: [
                            IconButton(
                              onPressed: () =>
                                  setState(() => _current = 'home'),
                              icon: const Icon(
                                Iconsax.arrow_left,
                                size: 16,
                                color: Color(0xffafafaf),
                              ),
                            ),
                            const Text(
                              'Danh sách từ vựng',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Color(0xffafafaf),
                              ),
                            ),
                          ],
                        )),
                    Flexible(
                      child: Padding(
                        padding: const EdgeInsets.only(
                          left: 128.0,
                          right: 32.0,
                          top: 8.0,
                        ),
                        child: SingleChildScrollView(
                          child: GridView.builder(
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 3,
                              crossAxisSpacing: 16.0,
                              mainAxisSpacing: 20.0,
                            ),
                            itemCount: 15,
                            itemBuilder: (context, index) {
                              return Wordbutton(
                                title: 'Từ vựng ${index + 1}',
                                description: 'Mô tả ${index + 1}',
                                onPressed: () {
                                  print('Button pressed ${index + 1}');
                                },
                              );
                            },
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                          ),
                        ),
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
                      onButtonPressed: () {
                        print('Button pressed');
                      },
                    ),
                    const SizedBox(height: 20),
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
                    const SizedBox(height: 20),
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
            ),
          ],
        ),
      ),
    );
  }
}
