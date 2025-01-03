// ignore: file_names
// ignore_for_file: use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:my_project/Desktop/tab_screen/web_VocabDetailScreen.dart';
import 'package:my_project/Desktop/widgets/InforContainer.dart';
import 'package:my_project/Desktop/widgets/WordButton.dart';
import 'package:my_project/Api/VocabService.dart';
import 'package:loading_indicator/loading_indicator.dart';
import 'package:my_project/Desktop/widgets/loading_overlay.dart';

class VocabListScreen extends StatefulWidget {
  final double formWidth;
  final String category;
  final Function(String) setState;

  const VocabListScreen(
      {super.key,
      required this.formWidth,
      required this.setState,
      required this.category});

  @override
  State<VocabListScreen> createState() => _VocabListScreenState();
}

class _VocabListScreenState extends State<VocabListScreen> {
  late List<Map<String, dynamic>> _vocabList = [];
  bool _isLoading = false;
  bool _isEnd = false;
  String? _lastKey;
  final int _limit = 20;
  @override
  void initState() {
    super.initState();
    _fetchInitialData();
  }

  Future<void> _fetchInitialData() async {
    setState(() => _isLoading = true);
    try {
      final result = await VocabService.getVocabularyByCategory(widget.category,
          limit: _limit);
      setState(() {
        _vocabList =
            (result['data'] as List?)?.cast<Map<String, dynamic>>() ?? [];
        _lastKey = result['lastKey'];
        _isEnd = _vocabList.isEmpty;
      });
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading vocab: $error')),
        );
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _fetchMoreData() async {
    if (_isLoading || _isEnd) return;

    setState(() => _isLoading = true);
    try {
      final result = await VocabService.getVocabularyByCategory(
        widget.category,
        limit: _limit,
        startAfter: _lastKey,
      );
      final newData =
          (result['data'] as List?)?.cast<Map<String, dynamic>>() ?? [];
      setState(() {
        _vocabList.addAll(newData);
        _lastKey = result['lastKey'];
        _isEnd = newData.isEmpty;
      });
    } catch (error) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error loading more vocab: $error')),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Row(
        children: [
          _buildVocabList(),
          _buildInfoSidebar(),
        ],
      ),
    );
  }

  Widget _buildVocabList() {
    return Expanded(
      flex: 2,
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Container(
          decoration: const BoxDecoration(
            color: Colors.white,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildHeader(),
              Expanded(
                child: NotificationListener<ScrollNotification>(
                  onNotification: (scrollInfo) {
                    if (!_isLoading &&
                        scrollInfo.metrics.pixels ==
                            scrollInfo.metrics.maxScrollExtent) {
                      _fetchMoreData();
                    }
                    return true;
                  },
                  child: GridView.builder(
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      crossAxisSpacing: 16.0,
                      mainAxisSpacing: 16.0,
                      childAspectRatio: 1.0,
                    ),
                    itemCount: _vocabList.length + (_isLoading ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (index == _vocabList.length) {
                        return const Center(
                          child: LoadingOverlay(isLoading: true),
                        );
                      }
                      final vocab = _vocabList[index];

                      return SizedBox(
                        width: 40,
                        child: Wordbutton(
                          title: vocab['word'] ?? 'Từ vựng ${index + 1}',
                          description:
                              vocab['definition'] ?? 'Mô tả ${index + 1}',
                          onPressed: () {
                            _showVocabDialog(
                                context, vocab['word'] ?? 'unknown');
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
            3,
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
