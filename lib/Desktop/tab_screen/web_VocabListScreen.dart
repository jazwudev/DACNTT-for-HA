import 'package:flutter/material.dart';
import 'package:my_project/Api/VocabService.dart';
import 'package:my_project/Desktop/tab_screen/web_VocabDetailScreen.dart';
import 'package:my_project/Desktop/widgets/WordButton.dart';

class VocabListScreen extends StatefulWidget {
  final String category;
  const VocabListScreen({super.key, required this.category});

  @override
  State<VocabListScreen> createState() => _VocabListScreenState();
}

class _VocabListScreenState extends State<VocabListScreen> {
  late List<Map<String, dynamic>> _vocabList;
  final int _page = 1;
  final int _limit = 15;
  bool _isLoading = false;
  bool _isEnd = false;
  String? _lastKey;

  @override
  void initState() {
    super.initState();
    _vocabList = [];
    _loadVocabData();
  }

  void _loadVocabData() {
    setState(() {
      _isLoading = true;
    });
 
    VocabService.getVocabularyByCategory(widget.category, limit: _limit)
        .then((newData) {
      setState(() {
        var data = newData['data'];
        if (data is List) {
          _vocabList = List<Map<String, dynamic>>.from(data);
        } else {
          _vocabList = [];
        }
        _lastKey = newData['lastKey'];
        _isLoading = false;
      });
    }).catchError((error) {
      setState(() {
        _isLoading = false;
      });
      print("Error loading vocab data: $error");
    });
  }

  void _loadMoreData() {
    if (_isLoading || _isEnd) return;

    setState(() {
      _isLoading = true;
    });

    VocabService.getVocabularyByCategory(
      widget.category,
      limit: _limit,
      startAfter: _lastKey,
    ).then((newData) {
      setState(() {
        _isLoading = false;

        if (newData['data'] == null || newData['data'].isEmpty) {
          _isEnd = true;
          return;
        }

        var newVocabData = newData['data'];
        if (newVocabData is List) {
          _vocabList.addAll(List<Map<String, dynamic>>.from(newVocabData));
          _lastKey = newData['lastKey'];
        }
      });
    }).catchError((error) {
      setState(() {
        _isLoading = false;
      });
      print("Error loading more vocab data: $error");
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.category} - Từ vựng'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: _vocabList.isEmpty
            ? const Center(child: CircularProgressIndicator())
            : NotificationListener<ScrollNotification>(
                onNotification: (notification) {
                  if (notification is ScrollEndNotification &&
                      notification.metrics.pixels ==
                          notification.metrics.maxScrollExtent) {
                    _loadMoreData();
                  }
                  return false;
                },
                child: GridView.builder(
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      crossAxisSpacing: 16.0,
                      mainAxisSpacing: 8.0,
                    ),
                    itemCount: _vocabList.length + (_isLoading ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (index == _vocabList.length) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      final vocab = _vocabList[index];

                      return Container(
                        width: 40, // Height for each button
                        child: Wordbutton(
                          title: vocab['word'] ?? 'Từ vựng ${index + 1}',
                          description:
                              vocab['definition'] ?? 'Mô tả ${index + 1}',
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => VocabDetailScreen(
                                    word: vocab['word'] ?? 'unknown'),
                              ),
                            );
                          },
                        ),
                      );
                    }),
              ),
      ),
      floatingActionButton: _isEnd
          ? null
          : FloatingActionButton(
              onPressed: _loadMoreData,
              child: const Icon(Icons.arrow_downward),
            ),
    );
  }
}
