import 'package:flutter/material.dart';
import 'package:my_project/pages/Vocabularies/VocabDetailPage.dart';

class TopicDetailPage extends StatefulWidget {
  final String topic;
  final List<dynamic> vocabList;

  const TopicDetailPage({super.key, required this.topic, required this.vocabList});

  @override
  _TopicDetailPageState createState() => _TopicDetailPageState();
}

class _TopicDetailPageState extends State<TopicDetailPage> {
  late List<dynamic> filteredVocabList;
  String searchQuery = '';

  @override
  void initState() {
    super.initState();
    // Khởi tạo danh sách từ vựng đã lọc
    filteredVocabList = widget.vocabList;
  }

  void _filterVocab(String query) {
    setState(() {
      searchQuery = query;
      filteredVocabList = widget.vocabList
          .where((vocab) => vocab['word'].toLowerCase().contains(query.toLowerCase()))
          .toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.topic} Vocabulary'),
        actions: [
          IconButton(
            icon: Icon(Icons.search),
            onPressed: () {
              showSearch(
                context: context,
                delegate: VocabularySearchDelegate(vocabList: widget.vocabList, filterCallback: _filterVocab),
              );
            },
          ),
        ],
      ),
      body: ListView.builder(
        itemCount: filteredVocabList.length,
        itemBuilder: (context, index) {
          var vocab = filteredVocabList[index];
          return ListTile(
            title: Text(vocab['word']),
            subtitle: Text(vocab['meaning'] ?? 'No meaning available'),
            onTap: () {
              // Điều hướng đến trang chi tiết từ vựng
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => VocabDetailPage(vocab: vocab),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class VocabularySearchDelegate extends SearchDelegate {
  final List<dynamic> vocabList;
  final Function(String) filterCallback;

  VocabularySearchDelegate({required this.vocabList, required this.filterCallback});

  @override
  String? get searchFieldLabel => 'Search Vocabulary';

  @override
  List<Widget>? buildActions(BuildContext context) {
    return [
      IconButton(
        icon: Icon(Icons.clear),
        onPressed: () {
          query = '';
          filterCallback(query); // Reset filter when clearing the search
        },
      ),
    ];
  }

  @override
  Widget? buildLeading(BuildContext context) {
    return IconButton(
      icon: Icon(Icons.arrow_back),
      onPressed: () {
        close(context, null);
      },
    );
  }

  @override
  Widget buildResults(BuildContext context) {
    final List<dynamic> results = vocabList
        .where((vocab) => vocab['word'].toLowerCase().contains(query.toLowerCase()))
        .toList();
    return ListView.builder(
      itemCount: results.length,
      itemBuilder: (context, index) {
        var vocab = results[index];
        return ListTile(
          title: Text(vocab['word']),
          subtitle: Text(vocab['meaning'] ?? 'No meaning available'),
          onTap: () {
            // Điều hướng đến trang chi tiết từ vựng
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => VocabDetailPage(vocab: vocab),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    final List<dynamic> suggestions = vocabList
        .where((vocab) => vocab['word'].toLowerCase().startsWith(query.toLowerCase()))
        .toList();
    return ListView.builder(
      itemCount: suggestions.length,
      itemBuilder: (context, index) {
        var vocab = suggestions[index];
        return ListTile(
          title: Text(vocab['word']),
          subtitle: Text(vocab['meaning'] ?? 'No meaning available'),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => VocabDetailPage(vocab: vocab),
              ),
            );
          },
        );
      },
    );
  }
}
