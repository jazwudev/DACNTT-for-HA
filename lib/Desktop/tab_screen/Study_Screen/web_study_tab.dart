import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:zap/Api/CourseService.dart';
import 'package:zap/Api/ExerciseService.dart';
import 'package:zap/Api/UserService.dart';
import 'package:zap/Desktop/tab_screen/Study_Screen/Course/CourseDetailScreen.dart';
import 'package:zap/Desktop/tab_screen/Study_Screen/Dialogue/DialoguePage.dart';
import 'package:zap/Desktop/tab_screen/Study_Screen/Reading/ReadingExerciseScreen.dart';
import 'package:zap/Desktop/tab_screen/Study_Screen/Vocab/TopicScreen.dart';
import 'package:zap/Desktop/tab_screen/Study_Screen/Writing/WritingExerciseScreen.dart';
import 'package:zap/Desktop/tab_screen/Study_Screen/Grammar/ListGrammarExerciseScreen.dart';
import 'package:zap/Desktop/tab_screen/Study_Screen/Listening/ListeningExerciseListScreen.dart';
import 'package:zap/Desktop/tab_screen/Study_Screen/Speaking/SpeakingExercisesDesktopPage.dart';
import 'package:zap/Desktop/tab_screen/Study_Screen/TestScreen.dart';
import 'package:zap/Desktop/widgets/CustomCard.dart';

const TextStyle headerStyle = TextStyle(
  fontSize: 16,
  fontWeight: FontWeight.bold,
  color: Colors.black87,
);
const TextStyle subHeaderStyle = TextStyle(
  fontSize: 14,
  color: Colors.black54,
);
const TextStyle buttonTitleStyle = TextStyle(
  fontSize: 14,
  fontWeight: FontWeight.bold,
  color: Colors.black87,
);
const TextStyle buttonSubtitleStyle = TextStyle(
  fontSize: 12,
  color: Colors.black54,
);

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
  final FlutterSecureStorage _storage = const FlutterSecureStorage();
  bool isPremium = false;

  @override
  void initState() {
    super.initState();
    _initialize();
    courses = CourseService().getAllCourses();
    _exercisesFuture = ExerciseService().getGrammarExercises();
    fetchReadingExercises();
  }

  Future<void> _initialize() async {
    await _loadUserInfo();
  }

  Future<void> _loadUserInfo() async {
    try {
      final String? userId = await _storage.read(key: 'userId');

      if (userId == null) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
                content:
                    Text('User ID không tồn tại. Vui lòng đăng nhập lại.')),
          );
        }
        return;
      }

      final userData = await UserService().getUserProfile(userId);
      if (mounted) {
        setState(() {
          isPremium = (userData['premium'] is Map)
              ? (userData['premium']['isPremium'] as bool? ?? false)
              : false;
        });
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error loading user info: $e');
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Lỗi tải thông tin người dùng: $e')),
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

  void _navigateToDetail() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const SimulatedConversationPage(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: SafeArea(
        child: Scaffold(
          backgroundColor: Color(0xfff2f4fa),
          body: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(32.0),
              child: Center(
                child: SizedBox(
                  width: MediaQuery.of(context).size.width * 0.7,
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(20.0),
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
                                  style: headerStyle,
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
                                            child:
                                                Text('Lỗi: ${snapshot.error}'));
                                      } else if (!snapshot.hasData ||
                                          snapshot.data!.isEmpty) {
                                        return const Center(
                                            child:
                                                Text('Không có khoá học nào.'));
                                      } else {
                                        final courseList = snapshot.data!;
                                        return ListView.builder(
                                          scrollDirection: Axis.horizontal,
                                          itemCount: courseList.length,
                                          itemBuilder: (context, index) {
                                            final course = courseList[index];
                                            return Padding(
                                              padding:
                                                  const EdgeInsets.all(8.0),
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
                                  style: headerStyle,
                                ),
                                const SizedBox(height: 16),
                                Center(
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 40.0),
                                    child: GridView.count(
                                      shrinkWrap: true,
                                      crossAxisCount: 2,
                                      childAspectRatio: 3,
                                      crossAxisSpacing: 16,
                                      mainAxisSpacing: 16,
                                      children: [
                                        buildCustomButton(
                                          imageUrl:
                                              'https://png.pngtree.com/png-vector/20230729/ourlarge/pngtree-conversation-clipart-two-cartoon-characters-talking-to-each-other-vector-png-image_6810868.png',
                                          title: 'Đối thoại mô phỏng',
                                          subtitle:
                                              'Hãy học cách mở mồm cùng tôi',
                                          onPressed: isPremium
                                              ? _navigateToDetail
                                              : () {
                                                  ScaffoldMessenger.of(context)
                                                      .showSnackBar(
                                                    const SnackBar(
                                                        content: Text(
                                                            'Mua premium để mở khoá')),
                                                  );
                                                },
                                        ),
                                        buildCustomButton(
                                          imageUrl:
                                              'https://mcbooks.vn/wp-content/uploads/2017/08/hoc-tu-vung-tieng-anh-theo-chu-de-.jpg',
                                          title: 'Vocabulary',
                                          subtitle: 'Học từ vựng mỗi ngày!!',
                                          onPressed: () {
                                            Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (context) =>
                                                    const TopicScreen(),
                                              ),
                                            );
                                          },
                                        ),
                                        // Nút Listening
                                        buildCustomButton(
                                          imageUrl:
                                              'https://media.istockphoto.com/id/473026416/vector/child-using-headphones-listening-to-music.jpg?s=1024x1024&w=is&k=20&c=ohegvqyeFWYjvApWZp8Rggusgo0hM3i95UL7LnJ4XDs=',
                                          title: 'Listening',
                                          subtitle:
                                              'Rèn luyện kỹ năng nghe hiệu quả.',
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
                                        // Nút Reading: Kiểm tra readingExercises có null hay không
                                        buildCustomButton(
                                          imageUrl:
                                              'https://img.freepik.com/free-vector/girl-reading-books-white-background_1308-98960.jpg',
                                          title: 'Reading',
                                          subtitle: 'Học đọc hiệu quả với Zap.',
                                          onPressed: readingExercises != null
                                              ? () {
                                                  Navigator.push(
                                                    context,
                                                    MaterialPageRoute(
                                                      builder: (context) =>
                                                          ReadingExerciseScreen(
                                                        reading:
                                                            readingExercises,
                                                      ),
                                                    ),
                                                  );
                                                }
                                              : () {
                                                  ScaffoldMessenger.of(context)
                                                      .showSnackBar(
                                                    const SnackBar(
                                                        content: Text(
                                                            'Bài tập Reading chưa sẵn sàng.')),
                                                  );
                                                },
                                        ),
                                        // Nút Grammar
                                        buildCustomButton(
                                          imageUrl:
                                              'https://www.dreamlandpublications.com/wp-content/uploads/2023/02/9789350895948_1.jpg',
                                          title: 'Grammar',
                                          subtitle:
                                              'Hiểu sâu ngữ pháp tiếng Anh.',
                                          onPressed: () {
                                            Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (context) =>
                                                    ListGrammarExerciseScreen(
                                                  exercisesFuture:
                                                      _exercisesFuture,
                                                ),
                                              ),
                                            );
                                          },
                                        ),
                                        // Nút Speaking
                                        buildCustomButton(
                                          imageUrl:
                                              'https://yourserver.com/icons/speaking.png',
                                          title: 'Speaking',
                                          subtitle:
                                              'Cải thiện phát âm và giao tiếp.',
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
                                        // Nút Writing
                                        buildCustomButton(
                                          imageUrl:
                                              'https://yourserver.com/icons/writing.png',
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
                                  ),
                                ),
                                const SizedBox(height: 24),
                                Center(
                                  child: Divider(
                                    color: Colors.grey[100],
                                    thickness: 2,
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.all(10.0),
                                  child: Center(
                                    child: SizedBox(
                                      width: 400,
                                      child: buildCustomButton(
                                        imageUrl:
                                            'https://thumbs.dreamstime.com/b/cartoon-exam-22162286.jpg',
                                        title: 'Làm bài kiểm tra',
                                        subtitle: 'Kiểm tra kiến thức của bạn',
                                        onPressed: () {
                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (context) =>
                                                  const TestScreen(),
                                            ),
                                          );
                                        },
                                      ),
                                    ),
                                  ),
                                )
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget buildCustomButton({
    required String imageUrl,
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
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8.0),
                child: Image.network(
                  imageUrl,
                  height: 100,
                  width: 100,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Container(
                    color: Colors.grey[200],
                    height: 50,
                    width: 50,
                    child: const Icon(Icons.broken_image),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: buttonTitleStyle,
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: buttonSubtitleStyle,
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

/// Ví dụ widget CustomCard được giữ nguyên (hoặc tối ưu thêm nếu cần)
class CustomCard extends StatelessWidget {
  final String title;
  final String buttonText;
  final VoidCallback onButtonPressed;

  const CustomCard({
    super.key,
    required this.title,
    required this.buttonText,
    required this.onButtonPressed,
  });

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
                  style: subHeaderStyle,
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
                    style: const TextStyle(color: Colors.white, fontSize: 12),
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
