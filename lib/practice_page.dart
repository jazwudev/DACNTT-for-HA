import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';

class PracticePage extends StatefulWidget {
  const PracticePage({super.key});

  @override
  // ignore: library_private_types_in_public_api
  _PracticePageState createState() => _PracticePageState();
}

class _PracticePageState extends State<PracticePage> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1c49ff),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1c49ff),
        elevation: 0,
        actions: [
          IconButton(
            onPressed: () {
              // Add info action
            },
            icon: const Icon(
              Icons.info_outline,
              color: Colors.white,
            ),
          )
        ],
      ),
      body: Column(
        children: [
          const Icon(
            Iconsax.flash_15,
            color: Color(0xfffefefe),
            size: 50,
          ),
          const SizedBox(height: 16),

          const Text(
            'Ôn tập thông minh',
            style: TextStyle(
              color: Color(0xfffefefe),
              fontSize: 30,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 16),

          Expanded(
            child: PageView(
              controller: _pageController,
              onPageChanged: (index) {
                setState(() {
                  _currentPage = index;
                });
              },
              children: [
                _buildCard(
                  title: "1. Thu thập các khái niệm",
                  subtitle:
                      "Mỗi khi học khoá học, bạn sẽ mở khoá các khái niệm, và chúng sẽ xuất giện ở đây và bạn có thể ôn tập lại.",
                  description: "",
                  note:
                      "* khái niệm: những cách diễn đạt hoặc mẫu câu quan trọng trong một bài học.",
                ),
                _buildCard(
                  title: "2. Bắt đầu ôn tập thông minh",
                  subtitle:
                      "Ôn tập Thông minh đánh giá mức độ tiếp thu các khái niệm của bạn và tự động tạo tạo ra những bài học hiệu quả nhất dể giúp bạn học chúng mãi mãi!",
                  description: "",
                  note: "",
                ),
                _buildCard(
                  title: "3. Trở nên thành thạo!",
                  subtitle:
                      "Đánh giá về mức độ thânhf thạo của bạn sẽ dựa trên toàn bôh hoạt động của bạn trên Ứng dụng. Hãy cố hắng đạt 100% thành thạo--điều này sẽ tạo ra sự khác biệt lớn trong khả năng tiếng Anh của bạn!",
                  description: "",
                  note: "",
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          // Indicator
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
              3,
              (index) => Container(
                margin: const EdgeInsets.symmetric(horizontal: 4),
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: _currentPage == index ? Colors.white : Colors.grey,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: ElevatedButton(
                onPressed: () {},
                style: ElevatedButton.styleFrom(
                  foregroundColor: const Color(0xFF1c49ff),
                  backgroundColor: const Color(0xFFfefefe),
                  minimumSize: const Size(double.infinity, 50),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(50),
                  ),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Iconsax.crown,
                      size: 24.0,
                      color: Color(0xFF1c49ff),
                    ),
                    Expanded(
                      child: Text(
                        'Mua gói Speak Premium',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                )),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildCard({
    required String title,
    required String subtitle,
    required String description,
    required String note,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Card(
        color: const Color(0xFFfefefe),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 16),
              Center(
                child: Text(
                  title,
                  style: const TextStyle(
                    color: Color(0xff191919),
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 8),
              Center(
                child: Text(
                  subtitle,
                  style: const TextStyle(
                    color: Color(0xff626670),
                    fontSize: 14,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                description,
                style: const TextStyle(
                  color: Color(0xff626670),
                  fontSize: 14,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                note,
                style: const TextStyle(
                  color: Color(0xff626670),
                  fontSize: 12,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
