import 'package:flutter/material.dart';
import 'package:my_project/Api/CourseService.dart';
import 'package:my_project/Api/LessonService.dart';
import 'package:my_project/Desktop/tab_screen/Home/CourseDetailScreen.dart';
import 'package:my_project/Desktop/tab_screen/Home/VocabListScreen.dart';
import 'package:my_project/Desktop/widgets/InforContainer.dart';
import 'package:my_project/Desktop/widgets/CustomCard.dart';
import 'package:my_project/Desktop/widgets/loading_overlay.dart';
import 'package:my_project/Function/VocabFetch.dart';

class WebHomeTab extends StatefulWidget {
  const WebHomeTab({super.key});

  @override
  State<WebHomeTab> createState() => _WebHomeTabState();
}

class _WebHomeTabState extends State<WebHomeTab> {
  String _current = 'home';
  List<String> _categories = [];
  bool _isLoading = false;
  bool _hasMore = true;
  int _currentPage = 1;
  int? _selectedCategoryIndex;
  final ScrollController _scrollController = ScrollController();
  late Future<List<dynamic>> courses;
  late Future<List<dynamic>> lessons;

  @override
  void initState() {
    super.initState();
    _fetchCategories();
    courses = CourseService().getAllCourses();
    lessons = LessonService().getAllLessons();

    _scrollController.addListener(() {
      if (_scrollController.position.pixels ==
          _scrollController.position.maxScrollExtent) {
        _fetchMoreCategories();
      }
    });
  }

  Future<void> _fetchCategories() async {
    setState(() => _isLoading = true);
    try {
      final result = await CategoryHelper.fetchCategories(context, _currentPage, 10, _showErrorSnackBar);
      setState(() {
        _categories = result['categories'] ?? [];
        _hasMore = result['hasMore'] ?? false;
        _currentPage++;
      });
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _fetchMoreCategories() async {
    if (_isLoading || !_hasMore) return;

    setState(() => _isLoading = true);
    try {
      final result = await CategoryHelper.fetchCategories(context, _currentPage, 10, _showErrorSnackBar);
      setState(() {
        _categories.addAll(result['categories'] ?? []);
        _hasMore = result['hasMore'] ?? false;
        _currentPage++;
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
    Widget currentScreen;
    final formWidth = MediaQuery.of(context).size.width * 0.6;
    switch (_current) {
      case 'topic':
        currentScreen = _buildTopicScreen();
        break;
      case 'course':
        currentScreen = _buildCourseScreen();
        break;
      case 'courseDetail':
        currentScreen = CourseDetailScreen(
          course: _selectedCourse!,
          setState: (newState) {
            setState(() {
              _current = newState;
              _selectedCourse = null;
            });
          },
        );
        break;
      case 'vocab':
        if (_selectedCategoryIndex != null && _selectedCategoryIndex! < _categories.length) {
          currentScreen = VocabListScreen(
            formWidth: formWidth,
            category: _categories[_selectedCategoryIndex!],
            setState: (newState) {
              setState(() {
                _current = newState;
                _selectedCategoryIndex = null;
              });
            },
          );
        } else {
          currentScreen = _buildHomeScreen();
        }
        break;
      default:
        currentScreen = _buildHomeScreen();
    }

    return Scaffold(
      body: currentScreen,
    );
  }

  Widget _buildHomeScreen() {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Padding(
        padding: const EdgeInsets.all(0.0),
        child: Row(
          children: [
            Expanded(
              flex: 2,
              child: Container(
                decoration: const BoxDecoration(
                  color: Colors.white,
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: MediaQuery.of(context).size.width * 0.4,
                        height: MediaQuery.of(context).size.height * 0.2,
                        child: OutlinedButton(
                          onPressed: () {
                            setState(() {
                              _current = 'topic';
                            });
                          },
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: Color(0xFF1c49ff)),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8.0),
                            ),
                            overlayColor: const Color(0xFF1c49ff),
                            foregroundColor: Colors.black,
                          ).copyWith(
                            overlayColor:
                                MaterialStateProperty.all(Colors.transparent),
                          ),
                          child: const Text(
                            'Topic',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Colors.black,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(
                        height: 20,
                      ),
                      SizedBox(
                        width: MediaQuery.of(context).size.width * 0.4,
                        height: MediaQuery.of(context).size.height * 0.2,
                        child: OutlinedButton(
                          onPressed: () {
                            setState(() {
                              _current = 'course';
                            });
                          },
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: Color(0xFF1c49ff)),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8.0),
                            ),
                            overlayColor: const Color(0xFF1c49ff),
                            foregroundColor: Colors.black,
                          ).copyWith(
                            overlayColor:
                                MaterialStateProperty.all(Colors.transparent),
                          ),
                          child: const Text(
                            'Course',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Colors.black,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Expanded(
              flex: 1,
              child: Padding(
                padding: const EdgeInsets.only(left: 16.0, right: 32, top: 16),
                child: Column(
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
    );
  }

  Widget _buildTopicScreen() {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Padding(
        padding: const EdgeInsets.all(0.0),
        child: Row(
          children: [
            Expanded(
              flex: 2,
              child: Container(
                decoration: const BoxDecoration(
                  color: Colors.white,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.all(32),
                      child: Row(
                        children: [
                          Text(
                            'Danh sách chủ đề',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Color(0xffafafaf),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: _categories.isEmpty && !_isLoading
                          ? const Center(
                              child: Text('Không có dữ liệu', style: TextStyle(color: Colors.grey)),
                            )
                          : ListView.builder(
                              controller: _scrollController,
                              itemCount: _categories.length + ((_hasMore && _isLoading) ? 1 : 0),
                              itemBuilder: (context, index) {
                                if (index < _categories.length) {
                                  final category = _categories[index] ?? 'Không có danh mục';
                                  return Padding(
                                    padding: const EdgeInsets.only(left: 128.0, top: 16, right: 32),
                                    child: CourseCard(
                                      courseTitle: category,
                                      courseDescription: 'Learn web development with modern technologies.',
                                      courseImage: 'assets/images/CardCourseImage/CC001.png',
                                      onTap: () {
                                        setState(() {
                                          _current = 'vocab';
                                          _selectedCategoryIndex = index;
                                        });
                                      },
                                    ),
                                  );
                                } else {
                                  return const Center(child: CircularProgressIndicator());
                                }
                              },
                            ),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              flex: 1,
              child: Padding(
                padding: const EdgeInsets.only(left: 16.0, right: 32, top: 16),
                child: Column(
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
    );
  }

  Map<String, dynamic>? _selectedCourse;

  Widget _buildCourseScreen() {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Padding(
        padding: const EdgeInsets.all(0.0),
        child: Row(
          children: [
            Expanded(
              flex: 2,
              child: Container(
                decoration: const BoxDecoration(
                  color: Colors.white,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.all(32),
                      child: Text(
                        'Danh sách khóa học',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Color(0xffafafaf),
                        ),
                      ),
                    ),
                    Expanded(
                      child: FutureBuilder<List<dynamic>>(
                        future: courses,
                        builder: (context, snapshot) {
                          if (snapshot.connectionState == ConnectionState.waiting) {
                            return const Center(child: CircularProgressIndicator());
                          } else if (snapshot.hasError) {
                            return Center(child: Text('Error: ${snapshot.error}'));
                          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                            return const Center(child: Text('No courses available.'));
                          } else {
                            var courseList = snapshot.data!;
                            return ListView.builder(
                              itemCount: courseList.length,
                              itemBuilder: (context, index) {
                                var course = courseList[index];
                                return Padding(
                                  padding: const EdgeInsets.all(32),
                                  child: CourseCard(
                                    courseTitle: course['title'] ?? 'Khóa học không có tên',
                                    courseDescription: course['description'] ?? 'Không có mô tả',
                                    courseImage: 'assets/images/CardCourseImage/CC001.png',
                                    onTap: () {
                                      setState(() {
                                        _selectedCourse = course;
                                        _current = 'courseDetail';
                                      });
                                    },
                                  ),
                                );
                              },
                            );
                          }
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              flex: 1,
              child: Padding(
                padding: const EdgeInsets.only(left: 16.0, right: 32, top: 16),
                child: Column(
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
    );
  }
}