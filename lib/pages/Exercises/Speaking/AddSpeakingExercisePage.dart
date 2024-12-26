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

  final List<TextEditingController> _sampleSentenceControllers = [];

  void _addSampleSentence() {
    setState(() {
      _sampleSentenceControllers.add(TextEditingController());
    });
  }

  void _submitExercise() async {
    final String title = _titleController.text;
    final String subtitle = _subtitleController.text;

    final List<String> sampleSentences = _sampleSentenceControllers
        .map((controller) => controller.text)
        .where((text) => text.isNotEmpty)
        .toList();

    try {
      final result = await _apiService.addSpeakingExercise(title, subtitle, sampleSentences);
      // ignore: use_build_context_synchronously
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(result)));
    } catch (e) {
      // ignore: use_build_context_synchronously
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
            const SizedBox(height: 20),
            const Text(
              'Sample Sentences:',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: ListView.builder(
                itemCount: _sampleSentenceControllers.length,
                itemBuilder: (context, index) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10.0),
                    child: TextField(
                      controller: _sampleSentenceControllers[index],
                      decoration: InputDecoration(
                        labelText: 'Sentence ${index + 1}',
                        border: const OutlineInputBorder(),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: _addSampleSentence,
              child: const Text('Add Sentence'),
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
