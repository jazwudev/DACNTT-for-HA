import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class VocabularySearchDelegate extends SearchDelegate {
  @override
  List<Widget>? buildActions(BuildContext context) {
    return [
      IconButton(
        icon: const Icon(Icons.clear),
        onPressed: () {
          query = '';
        },
      ),
    ];
  }

  @override
  Widget? buildLeading(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.arrow_back),
      onPressed: () {
        close(context, null);
      },
    );
  }

  @override
  Widget buildResults(BuildContext context) {
    // Bạn có thể thực hiện các logic tìm kiếm ở đây.
    return FutureBuilder<QuerySnapshot>(
      future: FirebaseFirestore.instance.collection('vocabulary').get(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        // Lọc dữ liệu theo từ khoá
        final resultList = snapshot.data!.docs.where((doc) {
          final vocabData = doc.data() as Map<String, dynamic>;
          final word = vocabData['word'] as String;
          final category = vocabData['category'] as String;
          return word.toLowerCase().contains(query.toLowerCase()) ||
                 category.toLowerCase().contains(query.toLowerCase());
        }).toList();

        if (resultList.isEmpty) {
          return const Center(child: Text('No results found.'));
        }

        return ListView.builder(
          itemCount: resultList.length,
          itemBuilder: (context, index) {
            final vocabData = resultList[index].data() as Map<String, dynamic>;
            final word = vocabData['word'] as String;
            final definition = vocabData['meaning'] as String;
            return ListTile(
              title: Text(word),
              subtitle: Text(definition),
            );
          },
        );
      },
    );
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    return Container();
  }
}
