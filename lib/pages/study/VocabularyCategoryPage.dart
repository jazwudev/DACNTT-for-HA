import 'package:flutter/material.dart';
import 'package:my_project/pages/study/VocabularySearchDelegate.dart';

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
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = "";

  void _onSearchChanged(String query) {
    setState(() {
      _searchQuery = query.toLowerCase();
    });
  }

  @override
  Widget build(BuildContext context) {
    final filteredVocabularyList = widget.vocabularyList.where((vocab) {
      return vocab['word']!.toLowerCase().contains(_searchQuery);
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.category} Vocabulary'),
        actions: [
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
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              controller: _searchController,
              onChanged: _onSearchChanged,
              decoration: const InputDecoration(
                hintText: 'Search word...',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
            ),
          ),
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
