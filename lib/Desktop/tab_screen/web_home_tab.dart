import 'package:flutter/material.dart';
import 'package:my_project/Api/VocabService.dart';
import 'package:my_project/Desktop/tab_screen/VocabListScreen.dart';
import 'package:my_project/Desktop/widgets/InforContainer.dart';
import 'package:my_project/Desktop/widgets/CustomCard.dart';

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

  @override
  void initState() {
    super.initState();
    _fetchCategories();

    _scrollController.addListener(() {
      if (_scrollController.position.pixels == _scrollController.position.maxScrollExtent) {
        _fetchMoreCategories();
      }
    });
  }

  Future<void> _fetchCategories() async {
    setState(() => _isLoading = true);
    try {
      final result = await VocabService().getVocabulary(_currentPage, 10);
      setState(() {
        _categories = result['categories'];
        _hasMore = result['hasMore'];
        _currentPage++;
      });
    } catch (error) {
      setState(() => _isLoading = false);
      _showErrorSnackBar('Error loading categories: $error');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _fetchMoreCategories() async {
    if (_isLoading || !_hasMore) return;

    setState(() => _isLoading = true);
    try {
      final result = await VocabService().getVocabulary(_currentPage, 10);
      setState(() {
        _categories.addAll(result['categories']);
        _hasMore = result['hasMore'];
        _currentPage++;
      });
    } catch (error) {
      _showErrorSnackBar('Error loading more categories: $error');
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
    final formWidth = MediaQuery.of(context).size.width * 0.6;
    return Scaffold(
      body: _current == 'home'
          ? _buildHomeScreen()
          : _selectedCategoryIndex != null
              ? VocabListScreen(
                  formWidth: formWidth, 
                  category: _categories[_selectedCategoryIndex!], 
                  setState: (newState) {
                    setState(() {
                      _current = newState;
                      _selectedCategoryIndex = null;
                    });
                  }
                )
              : _buildHomeScreen(), // Fallback nếu có lỗi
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
                  border: Border(
                    left: BorderSide(color: Color(0xffe5e5e5), width: 2.0),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(left: 128.0, top: 32.0, bottom: 16),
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
                      child: _categories.isEmpty && !_isLoading
                          ? const Center(
                              child: Text('Không có dữ liệu', style: TextStyle(color: Colors.grey)),
                            )
                          : ListView.builder(
                              controller: _scrollController,
                              itemCount: _categories.length + ((_hasMore && _isLoading) ? 1 : 0),
                              itemBuilder: (context, index) {
                                if (index < _categories.length) {
                                  final category = _categories[index];
                                  return Padding(
                                    padding: const EdgeInsets.only(left: 128.0, top: 16, right: 32),
                                    child: CourseCard(
                                      courseTitle: category,
                                      courseDescription: 'Learn web development with modern technologies.',
                                      courseImage: 'assets/images/CardCourseImage/CC001.png',
                                      onTap: () {
                                        setState(() => _current = 'vocab');
                                        _selectedCategoryIndex = index;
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
                      description: 'Hoàn thành một bài học để tham gia bảng xếp hạng tuần này và thi đua với những người học khác',
                      onButtonPressed: () {},
                    ),
                    const SizedBox(height: 20),
                    InforContainer(
                      title: 'Title',
                      buttonText: 'Xem thêm',
                      imagePath: 'assets/images/cardcourseimage/CC001.png',
                      description: 'Hoàn thành một bài học để tham gia bảng xếp hạng tuần này và thi đua với những người học khác',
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
