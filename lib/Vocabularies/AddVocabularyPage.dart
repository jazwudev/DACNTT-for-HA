import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class AddVocabularyPage extends StatefulWidget {
  const AddVocabularyPage({super.key});

  @override
  _AddVocabularyPageState createState() => _AddVocabularyPageState();
}

class _AddVocabularyPageState extends State<AddVocabularyPage> {
  final TextEditingController wordController = TextEditingController();
  final TextEditingController meaningController = TextEditingController();
  final TextEditingController categoryController = TextEditingController();

  // Cập nhật apiUrl cho web và di động
  String apiUrl = '';

  @override
  void initState() {
    super.initState();
    if (kIsWeb) {
      apiUrl = 'http://localhost:8080/api/vocabulary'; // Dành cho web
    } else {
      apiUrl = 'http://10.0.2.2:8080/api/vocabulary'; // Dành cho Android Emulator
    }
  }

  Future<void> addVocabularyToApi(String word, String meaning, String category) async {
    final url = '$apiUrl/add';
    try {
      final response = await http.post(
        Uri.parse(url),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'word': word,
          'meaning': meaning,
          'category': category,
        }),
      );

      print('Response Status: ${response.statusCode}');
      print('Response Body: ${response.body}');

      if (response.statusCode == 201) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Vocabulary added successfully!')),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to add vocabulary')),
        );
      }
    } catch (error) {
      print('Error: $error');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('An error occurred')),
      );
    }
  }

  Future<void> addAutoVocabularies() async {
    final url = '$apiUrl/add-auto';
    try {
      final response = await http.post(
        Uri.parse(url),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'vocabulary': [
            {'word': 'apple', 'meaning': 'A fruit that is typically red, green, or yellow.', 'category': 'fruits'},
            {'word': 'car', 'meaning': 'A road vehicle with an engine, four wheels, and seats.', 'category': 'vehicles'},
            {'word': 'dog', 'meaning': 'A domesticated carnivorous mammal.', 'category': 'animals'},
          ]
        }),
      );

      if (response.statusCode == 201) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Auto vocabularies added successfully!')),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to add auto vocabularies')),
        );
      }
    } catch (error) {
      print('Error: $error');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('An error occurred')),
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
                        await addVocabularyToApi(word, meaning, category);
                        wordController.clear();
                        meaningController.clear();
                        categoryController.clear();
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
