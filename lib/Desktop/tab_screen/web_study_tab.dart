import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:my_project/Api/CourseService.dart';
import 'package:my_project/Api/ExerciseService.dart';
import 'package:my_project/Desktop/tab_screen/Home/CourseDetailScreen.dart';
import 'package:my_project/Desktop/tab_screen/Home/ReadingExerciseScreen.dart';
import 'package:my_project/Desktop/tab_screen/Home/TopicScreen.dart';
import 'package:my_project/Desktop/tab_screen/Home/WritingExerciseScreen.dart';
import 'package:my_project/Desktop/tab_screen/practice_games/ListGrammarExerciseScreen.dart';
import 'package:my_project/Desktop/tab_screen/practice_games/ListeningExerciseListScreen.dart';
import 'package:my_project/Desktop/tab_screen/practice_games/TestScreen.dart';
import 'package:my_project/Desktop/widgets/CustomCard.dart';
import 'package:my_project/Desktop/widgets/InforContainer.dart';

class WebStudyTab extends StatefulWidget {
  const WebStudyTab({super.key});

  @override
  State<WebStudyTab> createState() => _WebStudyTabState();
}

class _WebStudyTabState extends State<WebStudyTab> {
  String errorMessage = '';
  late Future<List<dynamic>> courses;
  late Future<List<Map<String, dynamic>>> _exercisesFuture;
  Map<String, dynamic>? readingExercises;

  @override
  void initState() {
    super.initState();
    courses = CourseService().getAllCourses();
    fetchReadingExercises();
    _exercisesFuture = ExerciseService().getGrammarExercises();
  }

  Future<void> fetchReadingExercises() async {
    try {
      final data = await ExerciseService.getReadingExercises();
      setState(() {
        readingExercises = data;
      });
    } catch (e) {
      setState(() {
        errorMessage = e.toString();
      });
    }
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
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.black54,
                      ),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      height: 200,
                      child: FutureBuilder<List<dynamic>>(
                        future: courses,
                        builder: (context, snapshot) {
                          if (snapshot.connectionState ==
                              ConnectionState.waiting) {
                            return const Center(
                                child: CircularProgressIndicator());
                          } else if (snapshot.hasError) {
                            return Center(
                                child: Text('Error: ${snapshot.error}'));
                          } else if (!snapshot.hasData ||
                              snapshot.data!.isEmpty) {
                            return const Center(
                                child: Text('No courses available.'));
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
                                    courseTitle: course['title'] ??
                                        'Khóa học không có tên',
                                    courseDescription:
                                        course['description'] ?? '',
                                    onTap: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) =>
                                              CourseDetailScreen(
                                                  course: course),
                                        ),
                                      );
                                    },
                                  ),
                                );
                              },
                            );
                          }
                        },
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SizedBox(
                            width: MediaQuery.of(context).size.width * 0.3,
                            child: const Divider(
                              color: Colors.black12,
                              thickness: 1,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Text(
                      "Luyện tập các kỹ năng",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.black54,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        buildCustomButton(
                          icon: FontAwesomeIcons.spellCheck,
                          iconColor: const Color(0xFF1c49ff),
                          title: 'Phát âm',
                          subtitle: 'Cùng luyện phát âm cùng Zap nhé!',
                          onPressed: () {},
                        ),
                      ],
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          children: [
                            buildCustomButton(
                              icon: FontAwesomeIcons.book,
                              iconColor: Colors.green,
                              title: 'Vocabulary',
                              subtitle: 'Học từ vựng mỗi ngày!!',
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    // ignore: prefer_const_constructors
                                    builder: (context) => TopicScreen(),
                                  ),
                                );
                              },
                            ),
                            buildCustomButton(
                              icon: FontAwesomeIcons.headphones,
                              iconColor: Colors.red,
                              title: 'Listening',
                              subtitle: 'Rèn luyện kỹ năng nghe hiệu quả.',
                              onPressed: () {
                                Navigator.push(context, 
                                  MaterialPageRoute(builder: (context) => const ListeningExerciseListScreen())
                                );
                              },
                            ),
                            buildCustomButton(
                              icon: FontAwesomeIcons.bookReader,
                              iconColor: Colors.yellow,
                              title: 'Reading',
                              subtitle: 'Học đọc hiệu quả với Zap.',
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => ReadingExerciseScreen(
                                        reading: readingExercises),
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                        Column(
                          children: [
                            buildCustomButton(
                              icon: FontAwesomeIcons.penFancy,
                              iconColor: Colors.orange,
                              title: 'Grammar',
                              subtitle: 'Hiểu sâu ngữ pháp tiếng Anh.',
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => ListGrammarExerciseScreen(
                                      exercisesFuture: _exercisesFuture,
                                    ),
                                  ),
                                );
                              },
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
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        const WritingExerciseScreen(),
                                  ),
                                );
                              },
                            ),
                          ],
                        )
                      ],
                    ),
                    const SizedBox(height: 16),
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SizedBox(
                            width: MediaQuery.of(context).size.width * 0.3,
                            child: const Divider(
                              color: Colors.black12,
                              thickness: 1,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Text(
                      "Các bài kiểm tra",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.black54,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const TestScreen(),
                  ],
                ),
              ),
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

  Widget buildCustomButton({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required VoidCallback onPressed,
  }) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: SizedBox(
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
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: Color(0xff4b4b4b),
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      subtitle,
                      textAlign: TextAlign.start,
                      style: const TextStyle(
                        color: Color(0xffafafaf),
                        fontSize: 12,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
