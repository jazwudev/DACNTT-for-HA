import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:my_project/pages/Courses/CourseTabPage.dart';
import 'package:my_project/pages/Exercises/Listening/ListeningExercisesPage.dart';
import 'package:my_project/pages/Lessons/LessonListPage.dart';
import 'package:my_project/pages/MyPersonalizedProgram/PersonalizedProgramPage.dart';
import 'package:my_project/reusable_card.dart';

class HomePageDesktop extends StatelessWidget {
  const HomePageDesktop({super.key});

  @override
  Widget build(BuildContext context) {
    String _currentScreen = 'home';
    double height = MediaQuery.of(context).size.height;
    double width = MediaQuery.of(context).size.width;

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          toolbarHeight: height * 0.07,
          backgroundColor: const Color(0XFFfdfdfd),
          shape: const Border(
            bottom: BorderSide(
              color: Color(0xeff4e4e3),
              width: 1,
            ),
          ),
          title: const Text(
            'Trang Chủ',
            style: TextStyle(
              color: Color(0xFF070707),
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          bottom: const TabBar(
            labelColor: Color(0XFF070707),
            unselectedLabelColor: Colors.grey,
            indicatorColor: Color(0xFF1c49ff),
            indicatorWeight: 5,
            labelStyle: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
            tabs: [
              Tab(text: 'Trang Chủ'),
              Tab(text: 'Khoá Học'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            Container(
              color: const Color(0xFFf3f3f3),
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Tiếp theo trong khoá học',
                    style: TextStyle(
                      fontSize: 20,
                      color: Color(0xff090909),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: Container(
                          height: height * 0.35,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(8),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.grey.withOpacity(0.2),
                                blurRadius: 4,
                              ),
                            ],
                          ),
                          child: const Center(
                            child: Text('Video Placeholder'),
                          ),
                        ),
                      ),
                      const SizedBox(width: 20),
                      Expanded(
                        flex: 1,
                        child: Card(
                          color: const Color(0xfffdfdfd),
                          child: Column(
                            children: [
                              SizedBox(
                                height: height * 0.07,
                                width: double.infinity,
                                child: ElevatedButton(
                                  onPressed: () {},
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFF1c49ff),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                  ),
                                  child: const Text(
                                    'Bắt đầu',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 30),
                  const Text(
                    'Bài học ngắn',
                    style: TextStyle(
                      fontSize: 20,
                      color: Color(0xff090909),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Expanded(
                    child: GridView.count(
                      crossAxisCount: 3, // Hiển thị 3 cột
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                      children: [
                        ReusableCard(
                          title: 'World Smart',
                          subtitle:
                              'Tăng cường vốn từ vựng của bạn trong vòng 1 phút',
                          iconData: Iconsax.bank,
                          iconColor: Colors.orange,
                          iconBgColor: Colors.orange,
                          onTap: () {},
                        ),
                        ReusableCard(
                          title: 'My Personalized Program',
                          subtitle: 'Cải thiện kỹ năng Speaking của bạn',
                          iconData: Iconsax.lamp_charge,
                          iconColor: const Color(0xFF1c49ff),
                          iconBgColor: const Color(0xFF1c49ff),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    const PersonalizedProgramPage(),
                              ),
                            );
                          },
                        ),
                        ReusableCard(
                          title: 'Lessons',
                          subtitle: 'Cùng luyện qua vài bài học nào',
                          iconData: Iconsax.book,
                          iconColor: Colors.green,
                          iconBgColor: Colors.green,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const LessonListPage(),
                              ),
                            );
                          },
                        ),
                        ReusableCard(
                          title: 'Listening',
                          subtitle: 'Hãy thử nghiệm lỗ tai của mình',
                          iconData: Iconsax.book,
                          iconColor: Colors.green,
                          iconBgColor: Colors.green,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    const ListeningExercisesPage(),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const CourseTabPage(),
          ],
        ),
      ),
    );
  }
}
