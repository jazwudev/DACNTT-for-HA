import 'package:flutter/material.dart';
import 'package:my_project/Api/GrammarApi.dart';
import 'package:my_project/Api/VocabularyApi.dart';

class AddVocabularyPage extends StatefulWidget {
  const AddVocabularyPage({super.key});

  @override
  _AddVocabularyPageState createState() => _AddVocabularyPageState();
}

class _AddVocabularyPageState extends State<AddVocabularyPage> {
  final TextEditingController wordController = TextEditingController();
  final TextEditingController meaningController = TextEditingController();
  final TextEditingController categoryController = TextEditingController();

  @override
  void initState() {
    super.initState();
    VocabularyApi.initialize();

  }

  Future<void> addVocabulary(String word, String meaning, String category) async {
    try {
      await VocabularyApi.addVocabulary(word, meaning, category);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vocabulary added successfully!')),
      );
      wordController.clear();
      meaningController.clear();
      categoryController.clear();
    } catch (error) {
      print('Error: $error');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to add vocabulary')),
      );
    }
  }

  Future<void> addAutoVocabularies() async {
    final vocabularies = [
      {'word': 'apple', 'meaning': 'A fruit that is typically red, green, or yellow.', 'category': 'fruits'},
      {'word': 'car', 'meaning': 'A road vehicle with an engine, four wheels, and seats.', 'category': 'vehicles'},
      {'word': 'dog', 'meaning': 'A domesticated carnivorous mammal.', 'category': 'animals'},
    ];
    try {
      await VocabularyApi.addAutoVocabulary(vocabularies);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Auto vocabularies added successfully!')),
      );
    } catch (error) {
      print('Error: $error');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to add auto vocabularies')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Vocabulary'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Add a New Vocabulary',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: wordController,
              decoration: const InputDecoration(
                labelText: 'Word',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: meaningController,
              decoration: const InputDecoration(
                labelText: 'Meaning',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: categoryController,
              decoration: const InputDecoration(
                labelText: 'Category',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () async {
                      final word = wordController.text.trim();
                      final meaning = meaningController.text.trim();
                      final category = categoryController.text.trim();

                      if (word.isNotEmpty && meaning.isNotEmpty && category.isNotEmpty) {
                        await addVocabulary(word, meaning, category);
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Please fill in all fields')),
                        );
                      }
                    },
                    child: const Text('Add Vocabulary'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () async {
                      await addAutoVocabularies();
                    },
                    child: const Text('Add Auto Vocabulary'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
