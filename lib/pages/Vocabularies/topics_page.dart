import 'package:flutter/material.dart';
import 'package:zap/Function/VocabFetch.dart';
import 'package:zap/pages/Vocabularies/TopicDetailsScreen.dart';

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
    return Padding(
      padding: const EdgeInsets.all(0.0),
      child: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(
            left: BorderSide(color: Color(0xffe5e5e5), width: 2.0),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'Danh sách chủ đề',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xffafafaf),
                ),
              ),
            ),
            Expanded(
              child: _categories.isEmpty && !_isLoading
                  ? const Center(
                      child: Text(
                        'Không có dữ liệu',
                        style: TextStyle(color: Colors.grey),
                      ),
                    )
                  : SingleChildScrollView(
                      child: ListView.builder(
                        controller: _scrollController,
                        itemCount: _categories.length +
                            ((_hasMore && _isLoading) ? 1 : 0),
                        itemBuilder: (context, index) {
                          if (index < _categories.length) {
                            final category = _categories[index];
                            return Padding(
                              padding: const EdgeInsets.all(16),
                              child: InkWell(
                                onTap: () {
                                  setState(() {
                                    _current = 'details';
                                    _selectedCategoryIndex = index;
                                  });
                                },
                                child: Container(
                                  padding: const EdgeInsets.all(8.0),
                                  margin: const EdgeInsets.only(bottom: 16),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(8),
                                    color: Colors.blue[100],
                                  ),
                                  child: Text(
                                    'Chủ đề $category',
                                    style: const TextStyle(fontSize: 18),
                                  ),
                                ),
                              ),
                            );
                          }
                          return const Padding(
                            padding: EdgeInsets.all(16),
                            child: Center(child: CircularProgressIndicator()),
                          );
                        },
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
