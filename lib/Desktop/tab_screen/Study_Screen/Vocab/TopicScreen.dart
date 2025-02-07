import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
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
    if (_scrollController.position.pixels ==
        _scrollController.position.maxScrollExtent) {
      _fetchMoreCategories();
    }
  }

  @override
  Widget build(BuildContext context) {
    final formWidth = MediaQuery.of(context).size.width * 0.7;
    return Scaffold(
      backgroundColor: const Color(0xfff2f4fa),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Container(
            width: MediaQuery.of(context).size.width * 0.7,
            child: Row(
              children: [
                Expanded(
                  flex: 2,
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Tiêu đề với nút Close (FontAwesome)
                        Padding(
                          padding: const EdgeInsets.all(20),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Danh sách chủ đề',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black54,
                                ),
                              ),
                              IconButton(
                                onPressed: () {
                                  Navigator.pop(context);
                                },
                                icon: const FaIcon(
                                  FontAwesomeIcons.times,
                                  color: Color(0xffafafaf),
                                  size: 20,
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
                              : GridView.builder(
                                  controller: _scrollController,
                                  gridDelegate:
                                      const SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: 2,
                                    childAspectRatio: 3,
                                    crossAxisSpacing: 8,
                                    mainAxisSpacing: 8,
                                  ),
                                  itemCount: _categories.length +
                                      ((_hasMore && _isLoading) ? 1 : 0),
                                  itemBuilder: (context, index) {
                                    if (index < _categories.length) {
                                      final category = _categories[index];
                                      return Padding(
                                        padding: const EdgeInsets.all(16),
                                        child: CourseCard(
                                          courseTitle: category,
                                          courseDescription: '',
                                          onTap: () {
                                            Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (context) =>
                                                    VocabListScreen(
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
              ],
            ),
          ),
        ),
      ),
    );
  }
}
