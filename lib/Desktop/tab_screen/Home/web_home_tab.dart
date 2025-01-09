import 'package:flutter/material.dart';
import 'package:my_project/Api/ExerciseService.dart';
import 'package:my_project/Desktop/tab_screen/Home/ListeningDetailScreen.dart';
import 'package:my_project/Desktop/tab_screen/Home/ListeningExerciseScreen.dart';
import 'package:my_project/Desktop/tab_screen/Home/TopicScreen.dart';
import 'package:my_project/Desktop/tab_screen/Home/VocabListScreen.dart';
import 'package:my_project/Desktop/tab_screen/Home/web_home_tab_components.dart/main_home_tab.dart';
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

  List<Map<String, dynamic>>? listeningExercises;
  Map<String, dynamic>? _selectedListening;


  String errorMessage = "";

  @override
  void initState() {
    super.initState();
    _fetchCategories();
    
    _scrollController.addListener(_onScroll);
    fetchListeningExercises();
  }

  void _onScroll() {
    if (_scrollController.position.pixels == _scrollController.position.maxScrollExtent) {
      _fetchMoreCategories();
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
      // case 'topic':
      //   currentScreen = TopicScreen(
      //     categories: _categories,
      //     isLoading: _isLoading,
      //     hasMore: _hasMore,
      //     scrollController: _scrollController,
      //     onCategoryTap: (index) {
      //       setState(() {
      //         _current = 'vocab';
      //         _selectedCategoryIndex = index;
      //       });
      //     },
      //   );
      //   break;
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
      case 'vocab':
        if (_selectedCategoryIndex != null && _selectedCategoryIndex! < _categories.length) {
          currentScreen = VocabListScreen(
            formWidth: formWidth,
            category: _categories[_selectedCategoryIndex!],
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
      onListeningPressed: () => setState(() => _current = 'listening'),
      onWritingPressed: () => setState(() => _current = 'writing'),
    );
  }
}