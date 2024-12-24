import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:my_project/pages/Courses/CourseTabPage.dart';
import 'package:my_project/pages/Exercises/Listening/ListeningExercisesPage.dart';
import 'package:my_project/pages/Lessons/LessonListPage.dart';
import 'package:my_project/pages/MyPersonalizedProgram/PersonalizedProgramPage.dart';
import 'package:my_project/pages/history_learning_page.dart';
import 'package:my_project/reusable_card.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    double height = MediaQuery.of(context).size.height;
    double width = MediaQuery.of(context).size.width;

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          toolbarHeight: height * 0.005,
          backgroundColor: const Color(0XFFfdfdfd),
          shape: const Border(
            bottom: BorderSide(
              color: Color(0xeff4e4e3),
              width: 1,
            ),
          ),
          bottom: const TabBar(
            tabAlignment: TabAlignment.center,
            labelColor: Color(0XFF070707),
            unselectedLabelColor: Colors.grey,
            indicatorColor: Color(0xFF1c49ff),
            indicatorWeight: 5,
            indicatorSize: TabBarIndicatorSize.label,
            labelStyle: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
            tabs: [
              Tab(
                text: 'Trang Chủ',
              ),
              Tab(
                text: 'Khoá Học',
              ),
              Tab(
                icon: Icon(Icons.fireplace_outlined),
              )
            ],
            
          ),
          
        ),
        body: TabBarView(
          children: [
            Container(
              color: const Color(0xFFf3f3f3),
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TextButton(
                        onPressed: () {},
                        child: const Row(
                          children: [
                            Text(
                              'Tiếp theo trong khoá học',
                              style: TextStyle(
                                  fontSize: 18,
                                  color: Color(0xff090909),
                                  fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(
                        width: width * 0.8,
                        height: height * 0.25,
                        child: Column(
                          children: [
                            const Expanded(
                                child: Text('cho một cái video ở đây nè')),
                            Card(
                              color: const Color(0xfffdfdfd),
                              child: Column(
                                children: [
                                  SizedBox(
                                    height: height * 0.07,
                                    width: width * 0.8,
                                    child: ElevatedButton(
                                      onPressed: () {},
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor:
                                            const Color(0xFF1c49ff),
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(8),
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
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'Bài học ngắn',
                        style: TextStyle(
                            fontSize: 18,
                            color: Color(0xff090909),
                            fontWeight: FontWeight.bold),
                      ),
                      // Tạo các ReusableCard
                      const SizedBox(height: 10),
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
                              builder: (context) => const ListeningExercisesPage(),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const CourseTabPage(),
            const HistoryLearningPage(),
          ],
        ),
      ),
    );
  }
}
