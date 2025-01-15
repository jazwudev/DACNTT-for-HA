import 'package:flutter/material.dart';
import 'package:my_project/Desktop/tab_screen/Study_Screen/Vocab/VocabListScreen.dart';
import 'package:my_project/Desktop/widgets/CustomCard.dart';
import 'package:my_project/Desktop/widgets/InforContainer.dart';
import 'package:my_project/Function/VocabFetch.dart';

class TopicScreen extends StatefulWidget {
  const TopicScreen({super.key});

  @override
  State<TopicScreen> createState() => _TopicScreenState();
}

class _TopicScreenState extends State<TopicScreen> {
  bool _isLoading = false;
  bool _hasMore = true;
  List<String> _categories = [];
  String errorMessage = '';
  final ScrollController _scrollController = ScrollController();
  int _currentPage = 1;

  @override
  void initState() {
    super.initState();
    _fetchCategories();
    _scrollController.addListener(_onScroll);
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> _fetchCategories() async {
    setState(() => _isLoading = true);
    try {
      final result = await CategoryHelper.fetchCategories(
        context,
        _currentPage,
        10,
        _showErrorSnackBar,
      );
      setState(() {
        _categories = result['categories'];
        _hasMore = result['hasMore'];
      });
    } catch (e) {
      setState(() {
        errorMessage = 'Failed to load categories: $e';
      });
      _showErrorSnackBar(errorMessage);
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _fetchMoreCategories() async {
    if (_isLoading || !_hasMore) return;

    setState(() => _isLoading = true);
    try {
      final result = await CategoryHelper.fetchCategories(
        context,
        _currentPage + 1,
        10,
        _showErrorSnackBar,
      );
      setState(() {
        _categories.addAll(result['categories']);
        _hasMore = result['hasMore'];
        _currentPage++;
      });
    } catch (e) {
      setState(() {
        errorMessage = 'Failed to load more categories: $e';
      });
      _showErrorSnackBar(errorMessage);
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _onScroll() {
    if (_scrollController.position.pixels == _scrollController.position.maxScrollExtent) {
      _fetchMoreCategories();
    }
  }

  @override
  Widget build(BuildContext context) {
    final formWidth = MediaQuery.of(context).size.width * 0.6;
    return Scaffold(
      backgroundColor: Colors.white,
      body: Padding(
        padding: const EdgeInsets.all(16.0),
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
                      padding: EdgeInsets.all(0),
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
                              child: Text(
                                'Không có dữ liệu',
                                style: TextStyle(color: Colors.grey),
                              ),
                            )
                          : ListView.builder(
                              controller: _scrollController,
                              itemCount: _categories.length + ((_hasMore && _isLoading) ? 1 : 0),
                              itemBuilder: (context, index) {
                                if (index < _categories.length) {
                                  final category = _categories[index];
                                  return Padding(
                                    padding: const EdgeInsets.all(16),
                                    child: CourseCard(
                                      courseTitle: category,
                                      courseDescription: 'Learn web development with modern technologies.',
                                      onTap: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) => VocabListScreen(
                                              formWidth: formWidth,
                                              category: category,
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                                  );
                                } else {
                                  return const Center(
                                    child: CircularProgressIndicator(),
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
                padding: const EdgeInsets.all(16),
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