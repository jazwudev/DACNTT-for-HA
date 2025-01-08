import 'package:flutter/material.dart';
import 'package:my_project/Api/ExerciseService.dart';
import 'package:my_project/Desktop/tab_screen/Home/CourseDetailScreen.dart';
import 'package:my_project/Desktop/tab_screen/Home/CourseScreen.dart';
import 'package:my_project/Desktop/tab_screen/Home/ListeningDetailScreen.dart';
import 'package:my_project/Desktop/tab_screen/Home/ListeningExerciseScreen.dart';
import 'package:my_project/Desktop/tab_screen/Home/ReadingDetailScreen.dart';
import 'package:my_project/Desktop/tab_screen/Home/ReadingExerciseScreen.dart';
import 'package:my_project/Desktop/tab_screen/Home/TopicScreen.dart';
import 'package:my_project/Desktop/tab_screen/Home/VocabListScreen.dart';
import 'package:my_project/Desktop/tab_screen/Home/WritingDetailScreen.dart';
import 'package:my_project/Desktop/tab_screen/Home/WritingExerciseScreen.dart';
import 'package:my_project/Desktop/tab_screen/Home/web_home_tab_components.dart/main_home_tab.dart';
import 'package:my_project/Api/CourseService.dart';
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
  Map<String, dynamic>? _selectedCourse;

  Map<String, dynamic>? readingExercises;
  Map<String, dynamic>? _selectedReading;

  List<Map<String, dynamic>>? listeningExercises;
  Map<String, dynamic>? _selectedListening;

  Map<String, dynamic>? _selectedWriting;

  String errorMessage = "";

  @override
  void initState() {
    super.initState();
    _fetchCategories();
    courses = CourseService().getAllCourses();
    _scrollController.addListener(_onScroll);
    fetchReadingExercises();
    fetchListeningExercises();
  }

  void _onScroll() {
    if (_scrollController.position.pixels == _scrollController.position.maxScrollExtent) {
      _fetchMoreCategories();
    }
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

  Future<void> fetchListeningExercises() async {
    try {
      final data = await ExerciseService().getListeningExercises();
      if (!mounted) return;
      setState(() {
        listeningExercises = List<Map<String, dynamic>>.from(data);
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error fetching exercises: $e')),
        );
      }
    }
  }

  Future<void> _fetchCategories() async {
    setState(() => _isLoading = true);
    try {
      final result = await CategoryHelper.fetchCategories(
          context, _currentPage, 10, _showErrorSnackBar);
      setState(() {
        _categories = result['categories'];
        _hasMore = result['hasMore'];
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
      final result = await CategoryHelper.fetchCategories(
          context, _currentPage, 10, _showErrorSnackBar);
      setState(() {
        _categories.addAll(result['categories']);
        _hasMore = result['hasMore'];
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
        currentScreen = TopicScreen(
          categories: _categories,
          isLoading: _isLoading,
          hasMore: _hasMore,
          scrollController: _scrollController,
          onCategoryTap: (index) {
            setState(() {
              _current = 'vocab';
              _selectedCategoryIndex = index;
            });
          },
        );
        break;
      case 'course':
        currentScreen = CourseScreen(
          courses: courses,
          onCourseTap: (course) {
            setState(() {
              _selectedCourse = course;
              _current = 'courseDetail';
            });
          },
        );
        break;
      case 'reading':
        currentScreen = ReadingExerciseScreen(
          reading: readingExercises,
          onReadingTap: (reading) {
            setState(() {
              _selectedReading = reading;
              _current = 'readingDetail';
            });
          },
          setState: (newState) {
            setState(() {
              _current = newState;
            });
          },
        );
        break;
      case 'readingDetail':
        currentScreen = ReadingDetailScreen(
          reading: _selectedReading!,
          setState: (newState) {
            setState(() {
              _current = newState;
              _selectedReading = null;
            });
          },
        );
        break;
      case 'listening':
        currentScreen = ListeningExerciseScreen(
          onListeningTap: (listening) {
            setState(() {
              _selectedListening = listening;
              _current = 'listeningDetail';
            });
          },
          setState: (newState) {
            setState(() {
              _current = newState;
            });
          },
        );
        break;
      case 'listeningDetail':
        currentScreen = ListeningDetailScreen(
          video: _selectedListening!,
          setState: (newState) {
            setState(() {
              _current = newState;
              _selectedListening = null;
            });
          },
        );
        break;
      case 'writing':
        currentScreen = WritingExerciseScreen(
          onWritingTap: (writing) {
            setState(() {
              _selectedWriting = writing;
              _current = 'writingDetail';
            });
          },
          setState: (newState) {
            setState(() {
              _current = newState;
            });
          },
        );
        break;
      case 'writingDetail':
        currentScreen = WritingDetailScreen(
          writing: _selectedWriting!,
          setState: (newState) {
            setState(() {
              _current = newState;
              _selectedWriting = null;
            });
          },
        );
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
    return HomeScreen(
      onTopicPressed: () => setState(() => _current = 'topic'),
      onCoursePressed: () => setState(() => _current = 'course'),
      onReadingPressed: () => setState(() => _current = 'reading'),
      onListeningPressed: () => setState(() => _current = 'listening'),
      onWritingPressed: () => setState(() => _current = 'writing'),
    );
  }
}