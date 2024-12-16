import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:my_project/pages/Programs/PersonalizedProgramPage.dart';
import 'package:my_project/pages/Lessons/LessonListPage.dart';
import 'package:my_project/reusable_card.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    double height = MediaQuery.of(context).size.height;
    double width = MediaQuery.of(context).size.width;

    return DefaultTabController(
      length: 2,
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
            ],
          ),
        ),
        body: TabBarView(
          children: [
            // Trang Chủ Tab
            Container(
              color: const Color(0xFFf3f3f3),
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: 10),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          TextButton(
                            onPressed: () {},
                            child: Row(
                              children: const [
                                Text(
                                  'Tiếp theo trong khoá học',
                                  style: TextStyle(
                                      fontSize: 18,
                                      color: Color(0xff090909),
                                      fontWeight: FontWeight.bold),
                                ),
                                Icon(
                                  Icons.arrow_forward,
                                  size: 20,
                                  color: Color(0xff090909),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      SizedBox(
                        width: width * 0.8,
                        height: height * 0.25,
                        child: Card(
                          color: const Color(0xfffdfdfd),
                          child: Column(
                            children: [
                              SizedBox(
                                height: height * 0.08,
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
                      const SizedBox(height: 10),
                      // Tạo các ReusableCard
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
                    ],
                  ),
                ),
              ),
            ),
            // Khoá Học Tab
            // Khoá Học Tab
            Container(
              color: const Color(0xFFf3f3f3),
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 10),
                      const Padding(
                        padding: EdgeInsets.only(left: 16.0),
                        child: Text(
                          'Khoá học đã hoàn thành',
                          style: TextStyle(
                            fontSize: 18,
                            color: Color(0xff090909),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      ReusableCard(
                        title: 'Trời se lạnh.',
                        subtitle: "It's chilly.",
                        iconData: Iconsax.profile_circle,
                        iconColor: Colors.orange,
                        iconBgColor: Colors.orange,
                        onTap: () {},
                      ),
                      const SizedBox(height: 20),
                      const Padding(
                        padding: EdgeInsets.only(left: 16.0),
                        child: Text(
                          'Khoá học mới',
                          style: TextStyle(
                            fontSize: 18,
                            color: Color(0xff090909),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      // ListView Builder for Khoá học mới
                      SizedBox(
                        height: MediaQuery.of(context).size.height * 0.5,
                        child: ListView.builder(
                          itemCount: 5, // Số lượng 
                          itemBuilder: (context, index) {
                            return Padding(
                              padding:
                                  const EdgeInsets.symmetric(vertical: 8.0),
                              child: ReusableCard(
                                title: 'Khoá học $index',
                                subtitle: 'Giới thiệu về khoá học $index.',
                                iconData: Iconsax.book,
                                iconColor: const Color(0xFF1c49ff),
                                iconBgColor: const Color(0xFF1c49ff),
                                onTap: () {
                                  // Điều hướng hoặc logic chi tiết của khóa học
                                },
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
