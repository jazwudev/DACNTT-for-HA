import 'package:flutter/material.dart';
import 'package:my_project/Api/ExerciseService.dart';
import 'package:my_project/Desktop/tab_screen/Home/web_home_tab_components.dart/main_home_tab.dart';
import 'package:my_project/Function/VocabFetch.dart';

class WebHomeTab extends StatefulWidget {
  const WebHomeTab({super.key});

  @override
  State<WebHomeTab> createState() => _WebHomeTabState();
}

class _WebHomeTabState extends State<WebHomeTab> {
  final String _current = 'home';
  List<String> _categories = [];
  bool _isLoading = false;
  bool _hasMore = true;
  int _currentPage = 1;
  final ScrollController _scrollController = ScrollController();

  List<Map<String, dynamic>>? listeningExercises;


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
    switch (_current) {
      default:
        currentScreen = _buildHomeScreen();
    }

    return Scaffold(
      body: currentScreen,
    );
  }

  Widget _buildHomeScreen() {
    return const HomeScreen();
  }
}