import 'package:flutter/material.dart';
import 'package:my_project/Desktop/widgets/CustomCard.dart';
import 'package:my_project/Desktop/widgets/InforContainer.dart';

class TopicScreen extends StatelessWidget {
  final List<String> categories;
  final bool isLoading;
  final bool hasMore;
  final ScrollController scrollController;
  final Function(int) onCategoryTap;

  const TopicScreen({
    Key? key,
    required this.categories,
    required this.isLoading,
    required this.hasMore,
    required this.scrollController,
    required this.onCategoryTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Padding(
        padding: const EdgeInsets.all(16.0),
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
                      padding: EdgeInsets.all(0),
                      child: Row(
                        children: [
                          Text(
                            'Danh sách chủ đề',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Color(0xffafafaf),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: categories.isEmpty && !isLoading
                          ? const Center(
                              child: Text('Không có dữ liệu',
                                  style: TextStyle(color: Colors.grey)),
                            )
                          : ListView.builder(
                              controller: scrollController,
                              itemCount: categories.length + ((hasMore && isLoading) ? 1 : 0),
                              itemBuilder: (context, index) {
                                if (index < categories.length) {
                                  final category = categories[index];
                                  return Padding(
                                    padding: const EdgeInsets.all(16),
                                    child: CourseCard(
                                      courseTitle: category,
                                      courseDescription:
                                          'Learn web development with modern technologies.',
                                      courseImage:
                                          'assets/images/CardCourseImage/CC001.png',
                                      onTap: () => onCategoryTap(index),
                                    ),
                                  );
                                } else {
                                  return const Center(
                                      child: CircularProgressIndicator());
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
                padding: const EdgeInsets.all(16),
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