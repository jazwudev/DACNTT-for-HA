// ignore: file_names
// ignore_for_file: use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:my_project/Desktop/tab_screen/web_VocabDetailScreen.dart';
import 'package:my_project/Desktop/widgets/InforContainer.dart';
import 'package:my_project/Desktop/widgets/WordButton.dart';
import 'package:my_project/Function/VocabFetch.dart';

class VocabListScreen extends StatefulWidget {
  final double formWidth;
  final String category;
  final Function(String) setState;

  const VocabListScreen({
    super.key,
    required this.formWidth,
    required this.setState,
    required this.category,
  });

  @override
  State<VocabListScreen> createState() => _VocabListScreenState();
}

class _VocabListScreenState extends State<VocabListScreen> {
  late CategoryHelper _categoryHelper;

  @override
  void initState() {
    super.initState();
    _categoryHelper = CategoryHelper(
      context: context,
      setState: setState,
      category: widget.category,
      limit: 20,
    );
    _categoryHelper.fetchInitialData();
  }

  Future<void> _fetchMoreData() async {
    await _categoryHelper.fetchMoreData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Row(
        children: [
          _buildVocabList(), // Xây dựng danh sách từ vựng
          _buildInfoSidebar(), // Xây dựng phần sidebar
        ],
      ),
    );
  }

  Widget _buildVocabList() {
    return Expanded(
      flex: 2,
      child: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(left: BorderSide(color: Color(0xffe5e5e5), width: 2.0)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(), // Xây dựng tiêu đề
            Expanded(
              child: NotificationListener<ScrollNotification>(
                onNotification: (scrollInfo) {
                  if (!_categoryHelper.isLoading &&
                      scrollInfo.metrics.pixels == scrollInfo.metrics.maxScrollExtent) {
                    _fetchMoreData();
                  }
                  return true;
                },
                child: GridView.builder(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 5,
                    crossAxisSpacing: 8.0,
                    mainAxisSpacing: 8.0,
                    childAspectRatio: 1.0,
                  ),
                  itemCount: _categoryHelper.vocabList.length + (_categoryHelper.isLoading ? 1 : 0),
                  itemBuilder: (context, index) {
                    if (index == _categoryHelper.vocabList.length) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    final vocab = _categoryHelper.vocabList[index];

                    return SizedBox(
                      width: 40,
                      child: Wordbutton(
                        title: vocab['word'] ?? 'Từ vựng ${index + 1}',
                        description: vocab['definition'] ?? 'Mô tả ${index + 1}',
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => VocabDetailDialog(
                                word: vocab['word'] ?? 'unknown',
                              ),
                            ),
                          );
                        },
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showVocabDialog(BuildContext context, String word) {
    showDialog(
      context: context,
      builder: (context) => VocabDetailDialog(word: word),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.only(left: 16.0, top: 32.0, bottom: 16),
      child: Row(
        children: [
          IconButton(
            onPressed: () => widget.setState('home'),
            icon: const Icon(
              Iconsax.arrow_left,
              size: 16,
              color: Color(0xffafafaf),
            ),
          ),
          const Text(
            'Danh sách từ vựng',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Color(0xffafafaf),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoSidebar() {
    return Expanded(
      flex: 1,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: List.generate(
            3, // Giới hạn số lượng phần sidebar (3 mục)
            (index) => Padding(
              padding: const EdgeInsets.only(bottom: 20.0),
              child: InforContainer(
                title: 'Title',
                buttonText: 'Xem thêm',
                imagePath: 'assets/images/cardcourseimage/CC001.png',
                description:
                    'Hoàn thành một bài học để tham gia bảng xếp hạng tuần này và thi đua với những người học khác',
                onButtonPressed: () {
                  debugPrint('Info button $index pressed');
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
