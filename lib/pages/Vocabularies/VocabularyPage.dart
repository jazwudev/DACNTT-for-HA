import 'package:flutter/material.dart';
import 'package:my_project/Api/ApiService.dart';
import 'package:my_project/pages/Vocabularies/TopicDetailPage.dart';

class VocabularyPage extends StatefulWidget {
  const VocabularyPage({super.key});

  @override
  _VocabularyPageState createState() => _VocabularyPageState();
}

class _VocabularyPageState extends State<VocabularyPage> {
  late Future<dynamic> vocab;
  Map<String, List<dynamic>> vocabByTopic = {};

  @override
  void initState() {
    super.initState();
    ApiService.initialize();
    vocab = ApiService().getVocabulary(); // Lấy danh sách từ vựng từ API
  }

  Future<void> addVocabulary() async {
    try {
      // Dữ liệu từ vựng mới
      List<Map<String, dynamic>> vocabDataList = [
        {
          'word': 'airplane',
          'topic': 'Transport',
          'level': 'Intermediate',
          'pronunciation': 'ˈɛəˌpleɪn',
          'meaning': 'A powered flying vehicle with fixed wings.',
          'examples': [
            'The airplane landed safely at the airport.',
            'I am taking an airplane to New York tomorrow.',
          ],
        },
        {
          'word': 'cloud',
          'topic': 'Nature',
          'level': 'Beginner',
          'pronunciation': 'klaʊd',
          'meaning': 'A visible mass of condensed water vapor in the sky.',
          'examples': [
            'The sky is full of clouds today.',
            'There was a cloud in the shape of a dragon.',
          ],
        },
        {
          'word': 'kitchen',
          'topic': 'Home',
          'level': 'Beginner',
          'pronunciation': 'ˈkɪtʃɪn',
          'meaning': 'A room or area where food is prepared and cooked.',
          'examples': [
            'I love cooking in my kitchen.',
            'The kitchen was full of delicious smells.',
          ],
        },
        // Add more vocab data...
      ];

      // Gọi API để thêm từ vựng
      for (var vocabData in vocabDataList) {
        var response = await ApiService().addVocabulary(vocabData);

        // Kiểm tra kết quả trả về
        if (response != null) {
          print("Vocabulary added successfully: ${vocabData['word']}");
          setState(() {
            vocab = ApiService().getVocabulary(); // Reload danh sách
          });
        }
      }
    } catch (e) {
      print("Error adding vocabulary: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Vocabulary Topics'),
        actions: [
          IconButton(
            onPressed: addVocabulary,
            icon: const Icon(Icons.add), // Sử dụng icon thêm (add)
          ),
        ],
      ),
      body: FutureBuilder<dynamic>(
        future: vocab,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          if (snapshot.hasData) {
            var vocabData = snapshot.data as List;
            
            // Phân loại từ vựng theo topic
            vocabByTopic = {};
            for (var item in vocabData) {
              String topic = item['topic'];
              if (!vocabByTopic.containsKey(topic)) {
                vocabByTopic[topic] = [];
              }
              vocabByTopic[topic]!.add(item);
            }

            return ListView.builder(
              itemCount: vocabByTopic.keys.length,
              itemBuilder: (context, index) {
                String topic = vocabByTopic.keys.elementAt(index);
                return Card(
                  child: ListTile(
                    title: Text(topic),
                    onTap: () {
                      // Khi chọn topic, hiển thị danh sách từ vựng thuộc topic đó
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => TopicDetailPage(topic: topic, vocabList: vocabByTopic[topic]!),
                        ),
                      );
                    },
                  ),
                );
              },
            );
          }
          return const Center(child: Text('No vocab available.'));
        },
      ),
    );
  }
}


