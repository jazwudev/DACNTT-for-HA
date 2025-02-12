// lib/screens/TopicDetailsScreen.dart
import 'package:flutter/material.dart';
import 'package:my_project/Desktop/tab_screen/Study_Screen/Vocab/VocabDetailScreen.dart';
import 'package:my_project/Desktop/widgets/WordButton.dart';
import 'package:my_project/Function/VocabFetch.dart';

class TopicDetailsScreen extends StatefulWidget {
  final double width;
  final String category;
  final Function(String) setStateCallback;

  const TopicDetailsScreen({
    super.key,
    required this.width,
    required this.setStateCallback,
    required this.category,
  });

  @override
  State<TopicDetailsScreen> createState() => _TopicDetailsScreenState();
}

class _TopicDetailsScreenState extends State<TopicDetailsScreen> {
  late CategoryHelper _categoryHelper;

  @override
  void initState() {
    super.initState();
    _categoryHelper = CategoryHelper(
      context: context,
      setState: setState,
      category: widget.category,
      limit: 20,
      isMounted: mounted
    );
    _categoryHelper.fetchInitialData();
  }

  Future<void> _fetchMoreData() async {
    await _categoryHelper.fetchMoreData();
  }

  @override
  Widget build(BuildContext context) {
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
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => widget.setStateCallback('home'),
                    icon: const Icon(
                      Icons.arrow_back,
                      size: 16,
                      color: Color(0xffafafaf),
                    ),
                  ),
                  const Text(
                    'Chi tiết chủ đề',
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
              child: NotificationListener<ScrollNotification>(
                onNotification: (scrollInfo) {
                  if (!_categoryHelper.isLoading &&
                      scrollInfo.metrics.pixels ==
                          scrollInfo.metrics.maxScrollExtent) {
                    _fetchMoreData();
                  }
                  return true;
                },
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: SingleChildScrollView(
                    child: GridView.builder(
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3,
                        crossAxisSpacing: 16.0,
                        mainAxisSpacing: 20.0,
                      ),
                      itemCount: _categoryHelper.vocabList.length +
                          (_categoryHelper.isLoading ? 1 : 0),
                      itemBuilder: (context, index) {
                        if (index == _categoryHelper.vocabList.length) {
                          return const Center(
                              child: CircularProgressIndicator());
                        }
                        final vocab = _categoryHelper.vocabList[index];
                        return WordButton(
                          title: vocab['word'] ?? 'Từ vựng ${index + 1}',
                          description:
                              vocab['definition'] ?? 'Mô tả ${index + 1}',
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
                        );
                      },
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}