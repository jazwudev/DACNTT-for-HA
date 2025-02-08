import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:iconsax/iconsax.dart';
import 'package:my_project/Api/ExerciseService.dart';
import 'package:my_project/Api/TestService.dart';
import 'package:my_project/Api/UserService.dart';
import 'package:my_project/Desktop/widgets/test_button.dart';
import 'package:my_project/pages/Study/Courses/CourseTabPage.dart';
import 'package:my_project/pages/Exercises/Grammar/ListGrammarExerciseScreen.dart';
import 'package:my_project/pages/Exercises/Listening/ListeningExercisesPage.dart';
import 'package:my_project/pages/Exercises/Reading/ReadingExerciseScreen.dart';
import 'package:my_project/pages/Exercises/Speaking/SpeakingExercisesPage.dart';
import 'package:my_project/pages/Exercises/Writing/WritingExerciseScreen.dart';
import 'package:my_project/pages/Study/Dialogue/SimulatedConversationPage.dart';
import 'package:my_project/pages/test_page_mobile.dart';
import 'package:my_project/reusable_card.dart';
import 'package:shared_preferences/shared_preferences.dart';

class StudyPageMobile extends StatefulWidget {
  const StudyPageMobile({super.key});

  @override
  State<StudyPageMobile> createState() => _StudyPageMobileState();
}

class _StudyPageMobileState extends State<StudyPageMobile> {
  late Future<List<Map<String, dynamic>>> _exercisesFuture;
  Map<String, dynamic>? readingExercises;
  Map<String, dynamic>? tests;
  bool isLoading = false;
  String errorMessage = '';
  Map<String, dynamic>? _userData;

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
      String? userId = await _getUserId();
      if (userId != null && userId.isNotEmpty) {
        _userData = await UserService().getUserProfile(userId);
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

  Future<String?> _getUserId() async {
    if (kIsWeb) {
      return const FlutterSecureStorage().read(key: 'userId');
    } else {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString('userId');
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
            const CourseTabPage(),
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
                              'Cùng học và luyện tập các kỹ năng',
                              style: TextStyle(
                                  fontSize: 18,
                                  color: Color(0xff090909),
                                  fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                      _userData?['premium']['isPremium'] == true
                          ? ReusableCard(
                              title: 'Simulated Conversation',
                              subtitle: 'Đối thoại mô phỏng',
                              iconData: Iconsax.bitcoin_convert3,
                              iconColor: Colors.blue,
                              iconBgColor: Colors.blue,
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        const SimulatedConversationPage(),
                                  ),
                                );
                              },
                            )
                          : ReusableCard(
                              title: 'Simulated Conversation',
                              subtitle: 'Đối thoại mô phỏng',
                              iconData: Iconsax.bitcoin_convert3,
                              iconColor: Colors.blue,
                              iconBgColor: Colors.blue,
                              onTap: () {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                      content: Text('Mua premium để mở khoá')),
                                );
                              },
                            ),
                      ReusableCard(
                        title: 'Grammar',
                        subtitle: 'Cải thiện ngữ pháp của bạn',
                        iconData: Iconsax.book,
                        iconColor: Colors.blue,
                        iconBgColor: Colors.blue,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => ListGrammarExerciseScreen(
                                  exercisesFuture: _exercisesFuture),
                            ),
                          );
                        },
                      ),
                      ReusableCard(
                        title: 'Listening',
                        subtitle: 'Luyện nghe tiếng Anh hiệu quả',
                        iconData: Iconsax.headphone,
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
                      ReusableCard(
                        title: 'Speaking',
                        subtitle: 'Luyện nói tiếng Anh tự tin',
                        iconData: Iconsax.microphone,
                        iconColor: Colors.orange,
                        iconBgColor: Colors.orange,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const SpeakingExercisesPage(),
                            ),
                          );
                        },
                      ),
                      ReusableCard(
                        title: 'Reading',
                        subtitle: 'Nâng cao kỹ năng đọc hiểu',
                        iconData: Iconsax.book_1,
                        iconColor: Colors.purple,
                        iconBgColor: Colors.purple,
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
                      ReusableCard(
                        title: 'Writing',
                        subtitle: 'Viết tiếng Anh chuyên nghiệp',
                        iconData: Iconsax.edit,
                        iconColor: Colors.red,
                        iconBgColor: Colors.red,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const WritingExerciseScreen(),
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
                          style: const TextStyle(
                              color: Colors.red, fontSize: 16),
                        ),
                      )
                    : tests == null || tests!.isEmpty
                        ? const Center(
                            child: Text(
                              "Không có bài kiểm tra nào",
                              style: TextStyle(
                                  fontSize: 16, color: Colors.grey),
                            ),
                          )
                        : Container(
                            color: Colors.white,
                            child: ListView.builder(
                              padding: const EdgeInsets.all(16.0),
                              itemCount: tests!.length,
                              itemBuilder: (context, index) {
                                final entry =
                                    tests!.entries.elementAt(index);
                                final test = entry.value;
                                return Padding(
                                  padding:
                                      const EdgeInsets.only(bottom: 16.0),
                                  child: TestButton(
                                    title: test["title"],
                                    description: test["description"],
                                    onPressed: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) =>
                                              const TestPageMobile(),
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
