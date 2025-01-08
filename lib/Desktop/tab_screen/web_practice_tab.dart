import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:my_project/Desktop/tab_screen/practice_games/TestScreen.dart';
import 'package:my_project/Desktop/widgets/CustomCard.dart';
import 'package:my_project/Desktop/widgets/WordButton.dart';
import 'package:my_project/Function/VocabFetch.dart';
import 'package:my_project/Desktop/widgets/InforContainer.dart';
import 'package:my_project/Desktop/widgets/loading_overlay.dart';
import 'package:my_project/Desktop/widgets/game_button.dart';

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

  int? _selectedCategoryIndex;

  @override
  void initState() {
    super.initState();
    _fetchCategories();
  }

  Future<void> _fetchCategories() async {
    setState(() => _isLoading = true);
    try {
      final result = await CategoryHelper.fetchCategories(
        context,
        10,
        errorMessage as int,
        _showErrorSnackBar, // Pass the function as callback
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
          padding: const EdgeInsets.all(64.0),
          child: Row(
            children: [
              Expanded(
                flex: 2,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    const Text(
                      "Danh sách khoá học",
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.black54,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SizedBox(
                            width: 00,
                            child: Divider(
                              color: Color(0xfff5f6fc),
                              thickness: 2,
                              height: 10,
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Danh sách các nút
                    Row(
                      children: [
                        buildCustomButton(
                          icon: FontAwesomeIcons.spellCheck,
                          iconColor: Color(0xFF1c49ff),
                          title: 'Phát âm',
                          subtitle: 'Cùng luyện phát âm cùng Zap nhé!',
                          onPressed: () {
                            // Thêm logic khi nhấn nút
                          },
                        ),
                      ],
                    ),
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SizedBox(
                            width: 600,
                            child: Divider(
                              color: Color(0xfff5f6fc),
                              thickness: 2,
                              height: 10,
                            ),
                          ),
                        ],
                      ),
                    ),

                    Wrap(
                      spacing: 16,
                      runSpacing: 16,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            // Cột bên trái
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                buildCustomButton(
                                  icon: FontAwesomeIcons.book,
                                  iconColor: Colors.green,
                                  title: 'Vocabulary',
                                  subtitle: 'Học từ vựng mỗi ngày!!',
                                  onPressed: () {},
                                ),
                                const SizedBox(height: 16),
                                buildCustomButton(
                                  icon: FontAwesomeIcons.headphones,
                                  iconColor: Colors.red,
                                  title: 'Listening',
                                  subtitle: 'Rèn luyện kỹ năng nghe hiệu quả.',
                                  onPressed: () {},
                                ),
                                const SizedBox(height: 16),
                                buildCustomButton(
                                  icon: FontAwesomeIcons.bookReader,
                                  iconColor: Colors.yellow,
                                  title: 'Reading',
                                  subtitle: 'Học đọc hiệu quả với Zap.',
                                  onPressed: () {},
                                ),
                              ],
                            ),
                            // Cột bên phải
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                buildCustomButton(
                                  icon: FontAwesomeIcons.penFancy,
                                  iconColor: Colors.orange,
                                  title: 'Grammar',
                                  subtitle: 'Hiểu sâu ngữ pháp tiếng Anh.',
                                  onPressed: () {},
                                ),
                                const SizedBox(height: 16),
                                buildCustomButton(
                                  icon: FontAwesomeIcons.microphone,
                                  iconColor: Colors.purple,
                                  title: 'Speaking',
                                  subtitle: 'Cải thiện phát âm và giao tiếp.',
                                  onPressed: () {},
                                ),
                                const SizedBox(height: 16),
                                buildCustomButton(
                                  icon: FontAwesomeIcons.keyboard,
                                  iconColor: Colors.blue,
                                  title: 'Writing',
                                  subtitle: 'Phát triển kỹ năng viết.',
                                  onPressed: () {},
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SizedBox(
                            width: 600,
                            child: Divider(
                              color: Color(0xfff5f6fc),
                              thickness: 2,
                              height: 10,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Text(
                      "Các bài kiểm tra",
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.black54,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    // Hiển thị TestScreen tại đây
                    // const TestScreen(),
                  ],
                ),
              ),
              Expanded(
                flex: 1,
                child: Padding(
                  padding: const EdgeInsets.only(left: 32, right: 32, top: 16),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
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
            vertical: 50,
            horizontal: 20,
          ),
        ),
        onPressed: onPressed,
        child: Row(
          children: [
            Icon(
              icon,
              size: 40,
              color: iconColor,
            ),
            const SizedBox(width: 20),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Color(0xff4b4b4b),
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: Color(0xffafafaf),
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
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
