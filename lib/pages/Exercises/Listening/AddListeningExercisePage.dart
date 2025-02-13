// ignore_for_file: use_build_context_synchronously, library_private_types_in_public_api

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:zap/Api/ExerciseService.dart';

class AddListeningExercisePage extends StatefulWidget {
  const AddListeningExercisePage({super.key});

  @override
  _AddListeningExercisePageState createState() =>
      _AddListeningExercisePageState();
}

class _AddListeningExercisePageState extends State<AddListeningExercisePage> {
  File? _audioFile;
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _levelController = TextEditingController();
  final TextEditingController _transcriptController = TextEditingController();

  /// Danh sách câu hỏi
  final List<Map<String, dynamic>> _questions = [];

  bool _isUploading = false;

  /// Hàm chọn file âm thanh
  Future<void> _pickAudioFile() async {
    final result = await FilePicker.platform.pickFiles(type: FileType.audio);

    if (result != null && result.files.isNotEmpty) {
      setState(() {
        _audioFile = File(result.files.first.path!);
      });
    }
  }

  /// Hàm thêm câu hỏi mới
  void _addQuestion() {
    final questionController = TextEditingController();
    final optionAController = TextEditingController();
    final optionBController = TextEditingController();
    final optionCController = TextEditingController();
    final optionDController = TextEditingController();
    final answerController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Question'),
        content: SingleChildScrollView(
          child: Column(
            children: [
              TextField(
                autofillHints: null,
                controller: questionController,
                decoration: const InputDecoration(labelText: 'Question'),
              ),
              TextField(
                autofillHints: null,
                controller: optionAController,
                decoration: const InputDecoration(labelText: 'Option A'),
              ),
              TextField(
                autofillHints: null,
                controller: optionBController,
                decoration: const InputDecoration(labelText: 'Option B'),
              ),
              TextField(
                autofillHints: null,
                controller: optionCController,
                decoration: const InputDecoration(labelText: 'Option C'),
              ),
              TextField(
                autofillHints: null,
                controller: optionDController,
                decoration: const InputDecoration(labelText: 'Option D'),
              ),
              TextField(
                autofillHints: null,
                controller: answerController,
                decoration: const InputDecoration(labelText: 'Answer'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
            },
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              setState(() {
                _questions.add({
                  'question': questionController.text,
                  'options': [
                    optionAController.text,
                    optionBController.text,
                    optionCController.text,
                    optionDController.text,
                  ],
                  'answer': answerController.text,
                });
              });
              Navigator.pop(context);
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  /// Hàm upload bài tập nghe
  Future<void> _uploadExercise() async {
    if (_audioFile == null ||
        _titleController.text.isEmpty ||
        _levelController.text.isEmpty ||
        _transcriptController.text.isEmpty ||
        _questions.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Please fill all fields and select an audio file')),
      );
      return;
    }

    setState(() {
      _isUploading = true;
    });

    try {
      final response = await ExerciseService.addListeningExercise(
        audioFile: _audioFile!,
        title: _titleController.text,
        level: _levelController.text,
        transcript: _transcriptController.text,
        questions: _questions,
      );

      Navigator.pop(context);

      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Upload successful: ${response['message']}')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to upload exercise')),
      );
    } finally {
      setState(() {
        _isUploading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Upload Listening Exercise'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              autofillHints: null,
              controller: _titleController,
              decoration: const InputDecoration(labelText: 'Title'),
            ),
            const SizedBox(height: 8),
            TextField(
              autofillHints: null,
              controller: _levelController,
              decoration: const InputDecoration(labelText: 'Level'),
            ),
            const SizedBox(height: 8),
            TextField(
              autofillHints: null,
              controller: _transcriptController,
              maxLines: 3,
              decoration: const InputDecoration(labelText: 'Transcript'),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _pickAudioFile,
              child: Text(
                  _audioFile == null ? 'Select Audio File' : 'File Selected'),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _addQuestion,
              child: const Text('Add Question'),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: ListView.builder(
                itemCount: _questions.length,
                itemBuilder: (context, index) => ListTile(
                  title: Text(_questions[index]['question']),
                  subtitle: Text(
                      'Options: ${_questions[index]['options'].join(', ')}\nAnswer: ${_questions[index]['answer']}'),
                ),
              ),
            ),
            ElevatedButton(
              onPressed: _isUploading ? null : _uploadExercise,
              child: _isUploading
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text('Upload Exercise'),
            ),
          ],
        ),
      ),
    );
  }
}
