import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:my_project/Api/CourseService.dart';
import 'package:my_project/Api/ExerciseService.dart';
import 'package:my_project/Api/SimulatedConversationService.dart';
import 'package:my_project/Desktop/tab_screen/Home/web_home_tab_components.dart/SimulatedConversationDetail.dart';
import 'package:my_project/Desktop/tab_screen/Study_Screen/Course/CourseDetailScreen.dart';
import 'package:my_project/Desktop/tab_screen/Study_Screen/Reading/ReadingExerciseScreen.dart';
import 'package:my_project/Desktop/tab_screen/Study_Screen/Vocab/TopicScreen.dart';
import 'package:my_project/Desktop/tab_screen/Study_Screen/Writing/WritingExerciseScreen.dart';
import 'package:my_project/Desktop/tab_screen/Study_Screen/Grammar/ListGrammarExerciseScreen.dart';
import 'package:my_project/Desktop/tab_screen/Study_Screen/Listening/ListeningExerciseListScreen.dart';
import 'package:my_project/Desktop/tab_screen/Study_Screen/Speaking/SpeakingExercisesDesktopPage.dart';
import 'package:my_project/Desktop/tab_screen/Study_Screen/TestScreen.dart';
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
  final ValueNotifier<bool> _isLoadingNotifier = ValueNotifier<bool>(false);
  List<Map<String, dynamic>>? _dialogues;

  @override
  void initState() {
    super.initState();
    courses = CourseService().getAllCourses();
    fetchReadingExercises();
    _exercisesFuture = ExerciseService().getGrammarExercises();
    _fetchDialogues();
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

  Future<void> _fetchDialogues() async {
    try {
      _isLoadingNotifier.value = true;
      final dialogues = await SimulatedConversationService.getAllDialogues();
      if (mounted) {
        setState(() {
          _dialogues = dialogues;
        });
      }
    } catch (e) {
      _showErrorSnackBar(e);
    } finally {
      _isLoadingNotifier.value = false;
    }
  }

  void _showErrorSnackBar(dynamic error) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Failed to load dialogue: $error')),
    );
  }

  void _navigateToDetail(Map<String, dynamic> dialogue) {
    Navigator.push(
        context,
        MaterialPageRoute(
            builder: (context) => DialoguePage(dialogue: dialogue)));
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
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 16),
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
                    const SizedBox(height: 24),
                    const Text(
                      "Luyện tập các kỹ năng",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 16),
                    GridView.count(
                      shrinkWrap: true,
                      crossAxisCount: 2,
                      childAspectRatio: 3,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                      children: [
                        buildCustomButton(
                          icon: Iconsax.book,
                          iconColor: Colors.green,
                          title: 'Vocabulary',
                          subtitle: 'Học từ vựng mỗi ngày!!',
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const TopicScreen(),
                              ),
                            );
                          },
                        ),
                        buildCustomButton(
                          icon: Iconsax.headphone,
                          iconColor: Colors.red,
                          title: 'Listening',
                          subtitle: 'Rèn luyện kỹ năng nghe hiệu quả.',
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    const ListeningExerciseListScreen(),
                              ),
                            );
                          },
                        ),
                        buildCustomButton(
                          icon: Iconsax.book_1,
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
                        buildCustomButton(
                          icon: Iconsax.note_text,
                          iconColor: Colors.orange,
                          title: 'Grammar',
                          subtitle: 'Hiểu sâu ngữ pháp tiếng Anh.',
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => ListGrammarExerciseScreen(
                                    exercisesFuture: _exercisesFuture),
                              ),
                            );
                          },
                        ),
                        buildCustomButton(
                          icon: Iconsax.microphone_2,
                          iconColor: Colors.purple,
                          title: 'Speaking',
                          subtitle: 'Cải thiện phát âm và giao tiếp.',
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    const SpeakingExercisesDesktopPage(),
                              ),
                            );
                          },
                        ),
                        buildCustomButton(
                          icon: Iconsax.edit,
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
                    ),
                    const SizedBox(height: 24),
                    TextButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) => const TestScreen()),
                        );
                      },
                      child: const Text(
                        "Làm bài kiểm tra",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    ValueListenableBuilder<bool>(
                      valueListenable: _isLoadingNotifier,
                      builder: (context, isLoading, child) {
                        if (isLoading) {
                          return const Center(
                              child: CircularProgressIndicator());
                        }

                        if (_dialogues == null || _dialogues!.isEmpty) {
                          return const Center(
                              child: Text('No dialogues available'));
                        }

                        if (_dialogues is! List<Map<String, dynamic>>) {
                          return const Center(child: Text('Data format error'));
                        }

                        return SizedBox(
                          height: 300,
                          child: ListView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: _dialogues!.length,
                            itemBuilder: (context, index) {
                              Map<String, dynamic> currentDialogue =
                                  _dialogues![index];

                              List<Widget> dialogueWidgets =
                                  currentDialogue.entries.map((entry) {
                                String dialogueKey = entry.key;
                                Map<String, dynamic> dialogue = entry.value;

                                return CustomCard(
                                  title: dialogue['title'] ?? 'No Title',
                                  buttonText: 'Xem thêm',
                                  onButtonPressed: () => _navigateToDetail(
                                      {dialogueKey: dialogue}),
                                );
                              }).toList();

                              return Column(children: dialogueWidgets);
                            },
                          ),
                        );
                      },
                    )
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
                        title: 'Thông tin',
                        buttonText: 'Xem thêm',
                        imagePath: 'assets/images/cardcourseimage/CC001.png',
                        description:
                            'Hoàn thành một bài học để tham gia bảng xếp hạng tuần này và thi đua với những người học khác',
                        onButtonPressed: () {},
                      ),
                      const SizedBox(height: 20),
                      InforContainer(
                        title: 'Thông tin',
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
    return Card(
      color: Colors.white,
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onPressed,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              Icon(icon, size: 24, color: iconColor),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.black54,
                      ),
                      overflow: TextOverflow.ellipsis,
                      maxLines: 2,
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

class CustomCard extends StatelessWidget {
  final String title;
  final String buttonText;

  final VoidCallback onButtonPressed;

  const CustomCard({
    Key? key,
    required this.title,
    required this.buttonText,
    required this.onButtonPressed,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4.0,
      margin: const EdgeInsets.all(8.0),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12.0),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18.0,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16.0),
                ElevatedButton(
                  onPressed: onButtonPressed,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8.0),
                    ),
                  ),
                  child: Text(
                    buttonText,
                    style: const TextStyle(
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
