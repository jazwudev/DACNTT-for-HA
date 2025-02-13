// ignore_for_file: use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:zap/Api/ExerciseService.dart';

class AddSpeakingExercisePage extends StatefulWidget {
  const AddSpeakingExercisePage({super.key});

  @override
  // ignore: library_private_types_in_public_api
  _AddSpeakingExercisePageState createState() =>
      _AddSpeakingExercisePageState();
}

class _AddSpeakingExercisePageState extends State<AddSpeakingExercisePage> {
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
      final result = await ExerciseService()
          .addSpeakingExercise(title, subtitle, sampleSentences);
      Navigator.pop(context);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(result)));
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Error: $e')));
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
              autofillHints: null,
              controller: _titleController,
              decoration: const InputDecoration(labelText: 'Title'),
            ),
            TextField(
              autofillHints: null,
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
                      autofillHints: null,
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
