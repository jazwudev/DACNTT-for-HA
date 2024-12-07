import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:my_project/pages/study/VocabularySearchDelegate.dart';

class VocabularyLessonPage extends StatefulWidget {
  const VocabularyLessonPage({super.key});

  @override
  _VocabularyLessonPageState createState() => _VocabularyLessonPageState();
}

class _VocabularyLessonPageState extends State<VocabularyLessonPage> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = "";

  void _onSearchChanged(String query) {
    setState(() {
      _searchQuery = query.toLowerCase();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Vocabulary Lessons'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              controller: _searchController,
              onChanged: _onSearchChanged,
              decoration: const InputDecoration(
                hintText: 'Search by word or category...',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
            ),
          ),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance.collection('vocabulary').snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Center(child: Text('No vocabulary available.'));
                }

                final vocabularyList = snapshot.data!.docs.map((doc) {
                  final vocabData = doc.data() as Map<String, dynamic>;
                  return {
                    'word': vocabData['word'] as String,
                    'definition': vocabData['meaning'] as String,
                    'category': vocabData['category'] as String,
                  };
                }).toList();

                if (_searchQuery.isNotEmpty) {
                  vocabularyList.retainWhere((vocab) {
                    return vocab['word']!.toLowerCase().contains(_searchQuery) ||
                           vocab['category']!.toLowerCase().contains(_searchQuery);
                  });
                }

                // Lọc danh sách theo category
                Map<String, List<Map<String, String>>> groupedVocabulary = {};
                for (var vocab in vocabularyList) {
                  String category = vocab['category']!;
                  if (!groupedVocabulary.containsKey(category)) {
                    groupedVocabulary[category] = [];
                  }
                  groupedVocabulary[category]!.add(vocab);
                }

                return ListView.builder(
                  itemCount: groupedVocabulary.keys.length,
                  itemBuilder: (context, index) {
                    final category = groupedVocabulary.keys.elementAt(index);
                    return Card(
                      margin: const EdgeInsets.all(8.0),
                      child: ListTile(
                        title: Text(
                          category,
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        onTap: () {
                          // Điều hướng tới trang hiển thị từ vựng theo loại
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => VocabularyCategoryPage(
                                category: category,
                                vocabularyList: groupedVocabulary[category]!,
                              ),
                            ),
                          );
                        },
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// Trang hiển thị danh sách từ vựng theo category
class VocabularyCategoryPage extends StatefulWidget {
  final String category;
  final List<Map<String, String>> vocabularyList;

  const VocabularyCategoryPage({
    required this.category,
    required this.vocabularyList,
    super.key,
  });

  @override
  _VocabularyCategoryPageState createState() => _VocabularyCategoryPageState();
}

class _VocabularyCategoryPageState extends State<VocabularyCategoryPage> {
  // Controller để quản lý tìm kiếm
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = "";

  // Hàm lọc từ vựng theo từ khóa tìm kiếm
  void _onSearchChanged(String query) {
    setState(() {
      _searchQuery = query.toLowerCase();
    });
  }

  @override
  Widget build(BuildContext context) {
    // Lọc danh sách từ vựng theo từ khóa tìm kiếm
    final filteredVocabularyList = widget.vocabularyList.where((vocab) {
      return vocab['word']!.toLowerCase().contains(_searchQuery);
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.category} Vocabulary'),
        actions: [
          // Thanh tìm kiếm
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: IconButton(
              icon: const Icon(Icons.search),
              onPressed: () {
                showSearch(
                  context: context,
                  delegate: VocabularySearchDelegate(),
                );
              },
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Thanh tìm kiếm
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              controller: _searchController,
              onChanged: _onSearchChanged, // Gọi trực tiếp hàm lọc từ vựng
              decoration: const InputDecoration(
                hintText: 'Search word...',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
            ),
          ),
          // Danh sách từ vựng
          Expanded(
            child: ListView.builder(
              itemCount: filteredVocabularyList.length,
              itemBuilder: (context, index) {
                final vocab = filteredVocabularyList[index];
                return Card(
                  margin: const EdgeInsets.all(8.0),
                  child: ListTile(
                    title: Text(vocab['word']!),
                    subtitle: Text(vocab['definition']!),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

