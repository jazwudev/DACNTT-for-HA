import 'package:flutter/material.dart';
import 'package:my_project/Api/ApiService.dart';

class AddSpeakingExercisePage extends StatefulWidget {
  const AddSpeakingExercisePage({super.key});

  @override
  // ignore: library_private_types_in_public_api
  _AddSpeakingExercisePageState createState() => _AddSpeakingExercisePageState();
}

class _AddSpeakingExercisePageState extends State<AddSpeakingExercisePage> {
  final ApiService _apiService = ApiService();

  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _subtitleController = TextEditingController();
  final TextEditingController _sampleSentencesController = TextEditingController();

  // Hàm để gửi bài tập speaking
  void _submitExercise() async {
    final String title = _titleController.text;
    final String subtitle = _subtitleController.text;
    final List<String> sampleSentences = _sampleSentencesController.text.split(',');

    try {
      final result = await _apiService.addSpeakingExercise(title, subtitle, sampleSentences);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(result)));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Speaking Exercise')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(labelText: 'Title'),
            ),
            TextField(
              controller: _subtitleController,
              decoration: const InputDecoration(labelText: 'Subtitle'),
            ),
            TextField(
              controller: _sampleSentencesController,
              decoration: const InputDecoration(labelText: 'Sample Sentences (comma separated)'),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _submitExercise,
              child: const Text('Add Speaking Exercise'),
            ),
          ],
        ),
      ),
    );
  }
}
