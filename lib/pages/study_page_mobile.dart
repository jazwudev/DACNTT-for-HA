import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:iconsax/iconsax.dart';
import 'package:zap/Api/ExerciseService.dart';
import 'package:zap/Api/TestService.dart';
import 'package:zap/Desktop/widgets/test_button.dart';
import 'package:zap/pages/Study/Courses/CourseTabPage.dart';
import 'package:zap/pages/Exercises/Grammar/ListGrammarExerciseScreen.dart';
import 'package:zap/pages/Exercises/Listening/ListeningExercisesPage.dart';
import 'package:zap/pages/Exercises/Reading/ReadingExerciseScreen.dart';
import 'package:zap/pages/Exercises/Speaking/SpeakingExercisesPage.dart';
import 'package:zap/pages/Exercises/Writing/WritingExerciseScreen.dart';
import 'package:zap/pages/Study/Dialogue/SimulatedConversationPage.dart';
import 'package:zap/pages/Vocabularies/topics_page.dart';
import 'package:zap/pages/test_page_mobile.dart';
import 'package:zap/reusable_card.dart';

class StudyPageMobile extends StatefulWidget {
  final Map<String, dynamic>? userData;
  const StudyPageMobile({super.key, required this.userData});

  @override
  State<StudyPageMobile> createState() => _StudyPageMobileState();
}

class _StudyPageMobileState extends State<StudyPageMobile> {
  late Future<List<Map<String, dynamic>>> _exercisesFuture;
  Map<String, dynamic>? readingExercises;
  Map<String, dynamic>? tests;
  bool isLoading = false;
  String errorMessage = '';
  bool isPremium = false;
  @override
  void initState() {
    super.initState();
    _initialize();
    _exercisesFuture = ExerciseService().getGrammarExercises();
    fetchReadingExercises();
    fetchTests();
  }

  Future<void> _initialize() async {
    await _loadUserInfo();
  }

  Future<void> _loadUserInfo() async {
    try {
      if (mounted) {
        setState(() {
          isPremium = (widget.userData!['premium'] is Map)
              ? (widget.userData!['premium']['isPremium'] as bool? ?? false)
              : false;
        });
      } else {
        if (kDebugMode) {
          print('User ID is null or empty');
        }
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error loading user info: $e');
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to load user info: $e')),
        );
      }
    }
  }

  Future<void> fetchReadingExercises() async {
    try {
      final data = await ExerciseService.getReadingExercises();
      if (mounted) {
        setState(() {
          readingExercises = data;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          errorMessage = e.toString();
        });
      }
    }
  }

  Future<void> fetchTests() async {
    setState(() {
      isLoading = true;
      errorMessage = '';
    });
    try {
      final data = await TestService.getTests();
      if (mounted) {
        setState(() {
          tests = data;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          errorMessage = 'Failed to load tests: $e';
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    double height = MediaQuery.of(context).size.height;

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          toolbarHeight: height * 0.005,
          backgroundColor: Color(0XFFfdfdfd),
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
                text: 'Khoá Học',
              ),
              Tab(
                text: 'Kỹ năng',
              ),
              Tab(
                text: 'Kiểm tra',
              ),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            CourseTabPage(
              userId: widget.userData!['uid'],
            ),
            Container(
              color: Color(0xFFF3F3F3),
              child: SafeArea(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text(
                        'Cùng học và luyện tập các kỹ năng',
                        style: TextStyle(
                          fontSize: 18,
                          color: Color(0xFF090909),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),
                      ReusableCard(
                        title: 'Simulated Conversation',
                        subtitle: 'Đối thoại mô phỏng',
                        iconData: FontAwesomeIcons.robot,
                        iconColor: Colors.pink,
                        iconBgColor: Colors.pink.shade100,
                        onTap: () {
                          if (isPremium) {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    const SimulatedConversationPage(),
                              ),
                            );
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                  content: Text('Mua premium để mở khoá')),
                            );
                          }
                        },
                      ),
                      const SizedBox(height: 12),
                      ReusableCard(
                          title: 'Vocabulary',
                          subtitle: 'Học từ vựng mới',
                          iconData: FontAwesomeIcons.globe,
                          iconColor: Colors.brown,
                          iconBgColor: Colors.brown.shade100,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    const TopicsPage(),
                              ),
                            );
                          }),
                      const SizedBox(height: 12),
                      ReusableCard(
                        title: 'Grammar',
                        subtitle: 'Cải thiện ngữ pháp của bạn',
                        iconData: Iconsax.book,
                        iconColor: Colors.blue,
                        iconBgColor: Colors.blue.shade100,
                        onTap: () {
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
                      const SizedBox(height: 12),
                      ReusableCard(
                        title: 'Listening',
                        subtitle: 'Luyện nghe tiếng Anh hiệu quả',
                        iconData: Iconsax.headphone,
                        iconColor: Colors.green,
                        iconBgColor: Colors.green.shade100,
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
                      const SizedBox(height: 12),
                      ReusableCard(
                        title: 'Speaking',
                        subtitle: 'Luyện nói tiếng Anh tự tin',
                        iconData: Iconsax.microphone,
                        iconColor: Colors.orange,
                        iconBgColor: Colors.orange.shade100,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  const SpeakingExercisesPage(),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 12),
                      ReusableCard(
                        title: 'Reading',
                        subtitle: 'Nâng cao kỹ năng đọc hiểu',
                        iconData: Iconsax.book_1,
                        iconColor: Colors.purple,
                        iconBgColor: Colors.purple.shade100,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => ReadingExerciseScreen(
                                readingList: readingExercises,
                              ),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 12),
                      ReusableCard(
                        title: 'Writing',
                        subtitle: 'Viết tiếng Anh chuyên nghiệp',
                        iconData: Iconsax.edit,
                        iconColor: Colors.red,
                        iconBgColor: Colors.red.shade100,
                        onTap: () {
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
                ),
              ),
            ),
            isLoading
                ? const Center(child: CircularProgressIndicator())
                : errorMessage.isNotEmpty
                    ? Center(
                        child: Text(
                          errorMessage,
                          style:
                              const TextStyle(color: Colors.red, fontSize: 16),
                        ),
                      )
                    : tests == null || tests!.isEmpty
                        ? const Center(
                            child: Text(
                              "Không có bài kiểm tra nào",
                              style:
                                  TextStyle(fontSize: 16, color: Colors.grey),
                            ),
                          )
                        : Container(
                            color: Colors.white,
                            child: ListView.builder(
                              padding: const EdgeInsets.all(16.0),
                              itemCount: tests!.length,
                              itemBuilder: (context, index) {
                                final entry = tests!.entries.elementAt(index);
                                final test = entry.value;
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 16.0),
                                  child: TestButton(
                                    title: test["title"],
                                    description: test["description"],
                                    onPressed: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) =>
                                              const TestPageMobile(
                                            userId: '',
                                          ),
                                        ),
                                      );
                                    },
                                    imagePath:
                                        'assets/images/testimages/TI$index.png',
                                  ),
                                );
                              },
                            ),
                          ),
          ],
        ),
      ),
    );
  }
}
