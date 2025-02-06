// ignore_for_file: use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:iconsax/iconsax.dart';
import 'package:my_project/Desktop/tab_screen/Study_Screen/Vocab/VocabDetailScreen.dart';
import 'package:my_project/Desktop/widgets/InforContainer.dart';
import 'package:my_project/Desktop/widgets/WordButton.dart';
import 'package:my_project/Function/VocabFetch.dart';

class VocabListScreen extends StatefulWidget {
  final double formWidth;
  final String category;

  const VocabListScreen({
    super.key,
    required this.formWidth,
    required this.category,
  });

  @override
  State<VocabListScreen> createState() => _VocabListScreenState();
}

class _VocabListScreenState extends State<VocabListScreen> {
  late CategoryHelper _categoryHelper;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _categoryHelper = CategoryHelper(
      context: context,
      setState: setState,
      category: widget.category,
      limit: 20,
    );
    _fetchInitialData();
  }

  Future<void> _fetchInitialData() async {
    setState(() => _isLoading = true);
    try {
      await _categoryHelper.fetchInitialData();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error loading vocab: $e')),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _fetchMoreData() async {
    if (!_categoryHelper.isLoading && !_categoryHelper.isEnd) {
      await _categoryHelper.fetchMoreData();
    }
  }

  Widget _buildHeader() {
    return Padding(
      padding:
          const EdgeInsets.only(left: 16.0, right: 16.0, top: 32.0, bottom: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'Danh sách từ vựng: ${widget.category}',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Colors.black54,
            ),
          ),
          // Nút close ở góc phải
          IconButton(
            onPressed: () {
              Navigator.pop(context);
            },
            icon: const Icon(
              FontAwesomeIcons.close,
              size: 16,
              color: Color(0xffafafaf),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Container lớn sẽ có chiều rộng bằng 70% của màn hình
    return Scaffold(
      backgroundColor: const Color(0xfff2f4fa),
      body: Center(
        child: Container(
          width: MediaQuery.of(context).size.width * 0.7,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
          ),
          // Sử dụng CustomScrollView để cho phép cuộn toàn bộ nội dung (header + danh sách)
          child: CustomScrollView(
            slivers: [
              // Header
              SliverToBoxAdapter(child: _buildHeader()),
              // Nếu đang loading, hiển thị một loading indicator
              if (_isLoading)
                const SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(child: CircularProgressIndicator()),
                )
              // Nếu không có từ vựng nào
              else if (_categoryHelper.vocabList.isEmpty)
                const SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: Text(
                      "Không tìm thấy từ vựng nào trong danh mục này.",
                      style: TextStyle(color: Colors.grey),
                    ),
                  ),
                )
              // Phần danh sách từ vựng dưới dạng grid
              else
                SliverPadding(
                  padding: const EdgeInsets.all(8.0),
                  sliver: SliverGrid(
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 5,
                      crossAxisSpacing: 16.0,
                      mainAxisSpacing: 16.0,
                      childAspectRatio: 1.0,
                    ),
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        // Nếu đây là phần loading thêm (pagination)
                        if (index == _categoryHelper.vocabList.length) {
                          return const Center(
                              child: CircularProgressIndicator());
                        }
                        final vocab = _categoryHelper.vocabList[index];
                        return SizedBox(
                          width: 40,
                          child: WordButton(
                            title: vocab['word'] ?? 'Từ vựng ${index + 1}',
                            description:
                                vocab['definition'] ?? 'Mô tả ${index + 1}',
                            onPressed: () {
                              showDialog(
                                context: context,
                                builder: (BuildContext context) {
                                  return VocabDetailDialog(
                                    word: vocab['word'] ?? 'unknown',
                                  );
                                },
                              );
                            },
                          ),
                        );
                      },
                      childCount: _categoryHelper.vocabList.length +
                          (_categoryHelper.isEnd ? 0 : 1),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
