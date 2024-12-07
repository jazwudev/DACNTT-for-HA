import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:my_project/Api/VocabularyApi.dart';
import 'package:my_project/pages/study/VocabularyCategoryPage.dart';
import 'package:my_project/pages/study/VocabularySearchDelegate.dart';
import 'package:my_project/Api/VocabularyApi.dart';

class VocabularyLessonPage extends StatefulWidget {
  const VocabularyLessonPage({super.key});

  @override
  _VocabularyLessonPageState createState() => _VocabularyLessonPageState();
}

class _VocabularyLessonPageState extends State<VocabularyLessonPage> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = "";

  @override
  void initState() {
    super.initState();
    VocabularyApi.initialize();
  }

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
            child: FutureBuilder<List<Map<String, String>>>(
              future: VocabularyApi.getAllVocab(), 
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                }
                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(child: Text('No vocabulary available.'));
                }

                final vocabularyList = snapshot.data!;

                if (_searchQuery.isNotEmpty) {
                  vocabularyList.retainWhere((vocab) {
                    return vocab['word']!.toLowerCase().contains(_searchQuery) ||
                           vocab['category']!.toLowerCase().contains(_searchQuery);
                  });
                }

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
