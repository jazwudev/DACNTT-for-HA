import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:my_project/Api/CourseService.dart';
import 'package:my_project/Desktop/tab_screen/practice_games/TestScreen.dart';
import 'package:my_project/Desktop/tab_screen/practice_games/VideoTopicsScreen.dart';
import 'package:my_project/Desktop/widgets/CustomCard.dart';
import 'package:my_project/Desktop/widgets/InforContainer.dart';
import 'package:my_project/Function/VocabFetch.dart';

class WebPracticeTab extends StatefulWidget {
  const WebPracticeTab({super.key});

  @override
  State<WebPracticeTab> createState() => _WebPracticeTabState();
}

class _WebPracticeTabState extends State<WebPracticeTab> {
  bool _isLoading = false;
  bool _hasMore = true;
  List<String> _categories = [];
  String errorMessage = '';
  late Future<List<dynamic>> courses;
  int? _selectedCategoryIndex;

  @override
  void initState() {
    super.initState();
    _fetchCategories();
    courses = CourseService().getAllCourses();
  }

  Future<void> _fetchCategories() async {
    setState(() => _isLoading = true);
    try {
      final result = await CategoryHelper.fetchCategories(
        context,
        10,
        errorMessage as int,
        _showErrorSnackBar,
      );
      setState(() {
        _categories = result['categories'];
        _hasMore = result['hasMore'];
      });
    } catch (e) {
      setState(() {
        errorMessage = 'Failed to load categories: $e';
      });
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 2,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Danh sách khoá học",
                      style: TextStyle(
                        fontSize: 18,
                        color: Colors.black87,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),

                    SizedBox(
                      height: 200,
                      child: FutureBuilder<List<dynamic>>(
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
                              scrollDirection: Axis.horizontal,
                              itemCount: courseList.length,
                              itemBuilder: (context, index) {
                                var course = courseList[index];
                                return Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: CourseCard(
                                    courseTitle: course['title'] ?? 'Khóa học không có tên',
                                    courseDescription: course['description'] ?? '',
                                    // courseImage: course['image'] ?? 'assets/images/CardCourseImage/CC001.png',
                                    onTap: () {
                                    },
                                  ),
                                );
                              },
                            );
                          }
                        },
                      ),
                    ),
                    const SizedBox(height: 32),

                    Wrap(
                      spacing: 16,
                      runSpacing: 16,
                      children: [
                        buildCustomButton(
                          icon: FontAwesomeIcons.spellCheck,
                          iconColor: const Color(0xFF1c49ff),
                          title: 'Phát âm',
                          subtitle: 'Cùng luyện phát âm cùng Zap nhé!',
                          onPressed: () {
                            // Thêm logic khi nhấn nút
                          },
                        ),
                        buildCustomButton(
                          icon: FontAwesomeIcons.book,
                          iconColor: Colors.green,
                          title: 'Vocabulary',
                          subtitle: 'Học từ vựng mỗi ngày!!',
                          onPressed: () {},
                        ),
                        buildCustomButton(
                          icon: FontAwesomeIcons.headphones,
                          iconColor: Colors.red,
                          title: 'Listening',
                          subtitle: 'Rèn luyện kỹ năng nghe hiệu quả.',
                          onPressed: () {},
                        ),
                        buildCustomButton(
                          icon: FontAwesomeIcons.bookReader,
                          iconColor: Colors.yellow,
                          title: 'Reading',
                          subtitle: 'Học đọc hiệu quả với Zap.',
                          onPressed: () {},
                        ),
                        buildCustomButton(
                          icon: FontAwesomeIcons.penFancy,
                          iconColor: Colors.orange,
                          title: 'Grammar',
                          subtitle: 'Hiểu sâu ngữ pháp tiếng Anh.',
                          onPressed: () {},
                        ),
                        buildCustomButton(
                          icon: FontAwesomeIcons.microphone,
                          iconColor: Colors.purple,
                          title: 'Speaking',
                          subtitle: 'Cải thiện phát âm và giao tiếp.',
                          onPressed: () {},
                        ),
                        buildCustomButton(
                          icon: FontAwesomeIcons.keyboard,
                          iconColor: Colors.blue,
                          title: 'Writing',
                          subtitle: 'Phát triển kỹ năng viết.',
                          onPressed: () {},
                        ),
                        buildCustomButton(
                          icon: FontAwesomeIcons.keyboard,
                          iconColor: Colors.blue,
                          title: 'Video',
                          subtitle: 'Học thông qua video và ca nhạc.',
                          onPressed: () {
                            // if (index == 0) {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => VideoTopicsScreen(),
                                      ),
                                    );
                                  // } else {
                                    // Navigate to music learning screen
                                    // _navigateToMusicLearning(context);
                                  // }
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 32),

                    // Tiêu đề "Các bài kiểm tra"
                    const Text(
                      "Các bài kiểm tra",
                      style: TextStyle(
                        fontSize: 18,
                        color: Colors.black87,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Hiển thị TestScreen tại đây
                    const TestScreen(),
                  ],
                ),
              ),

              // Phần bên phải: Thông tin bổ sung
              Expanded(
                flex: 1,
                child: Padding(
                  padding: const EdgeInsets.only(left: 32),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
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
      ),
    );
  }

  // Widget tạo nút chức năng tùy chỉnh
  Widget buildCustomButton({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required VoidCallback onPressed,
  }) {
    return SizedBox(
      width: MediaQuery.of(context).size.width * 0.2,
      child: OutlinedButton(
        style: OutlinedButton.styleFrom(
          backgroundColor: Colors.white,
          side: const BorderSide(color: Color(0xffe5e5e5), width: 2),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          padding: const EdgeInsets.symmetric(
            vertical: 20,
            horizontal: 16,
          ),
        ),
        onPressed: onPressed,
        child: Row(
          children: [
            Icon(
              icon,
              size: 24,
              color: iconColor,
            ),
            const SizedBox(width: 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Color(0xff4b4b4b),
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: Color(0xffafafaf),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}