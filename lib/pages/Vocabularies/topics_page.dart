import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:zap/Function/VocabFetch.dart';
import 'package:zap/pages/Vocabularies/TopicDetailsScreen.dart';
import 'package:zap/reusable_card.dart';

class TopicsPage extends StatefulWidget {
  const TopicsPage({super.key});

  @override
  State<TopicsPage> createState() => _TopicsPageState();
}

class _TopicsPageState extends State<TopicsPage> {
  String _current = 'home';
  bool _isLoading = false;
  int _currentPage = 1;
  bool _hasMore = true;
  List<dynamic> _categories = [];
  final ScrollController _scrollController = ScrollController();
  int? _selectedCategoryIndex;

  @override
  void initState() {
    super.initState();
    _fetchCategories();

    _scrollController.addListener(() {
      if (_scrollController.position.pixels ==
          _scrollController.position.maxScrollExtent) {
        _fetchMoreCategories();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    double width = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Color(0xFFfdfdfd),
        shape: const Border(
          bottom: BorderSide(
            color: Color(0xeff4e4e3),
            width: 1,
          ),
        ),
        title: const Text(
          'Danh sách chủ đề',
          style: TextStyle(
              fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87),
        ),
      ),
      body: _current == 'home'
          ? _buildHomeScreen(width)
          : _selectedCategoryIndex != null
              ? TopicDetailsScreen(
                  width: width,
                  category: _categories[_selectedCategoryIndex!],
                  setStateCallback: (newState) {
                    setState(() {
                      _current = newState;
                      _selectedCategoryIndex = null;
                    });
                  },
                )
              : _buildHomeScreen(width),
    );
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
    CategoryHelper.showErrorSnackBar(context, message);
  }

  Widget _buildHomeScreen(double width) {
    return Container(
      color: Color(0xFFF8F9FA), // Màu nền tùy chỉnh
      child: _categories.isEmpty && !_isLoading
          ? const Center(
              child: Text(
                'Không có dữ liệu',
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            )
          : ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(8.0),
              itemCount:
                  _categories.length + ((_hasMore && _isLoading) ? 1 : 0),
              itemBuilder: (context, index) {
                if (index < _categories.length) {
                  final category = _categories[index];
                  return ReusableCard(
                    title: 'Chủ đề $category',
                    subtitle: 'Chi tiết chủ đề',
                    iconData: FontAwesomeIcons.globe,
                    iconColor: Colors.brown,
                    iconBgColor: Colors.brown.shade100,
                    onTap: () {
                      setState(() {
                        _current = 'details';
                        _selectedCategoryIndex = index;
                      });
                    },
                  );
                }
                return const Padding(
                  padding: EdgeInsets.all(16),
                  child: Center(child: CircularProgressIndicator()),
                );
              },
            ),
    );
  }
}
