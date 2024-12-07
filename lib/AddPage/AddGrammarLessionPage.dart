import 'package:flutter/material.dart';
import 'package:my_project/Api/GrammarApi.dart';

class AddGrammarLessionPage extends StatefulWidget {
  const AddGrammarLessionPage({Key? key}) : super(key: key);

  @override
  _AddGrammarLessionPageState createState() => _AddGrammarLessionPageState();
}

class _AddGrammarLessionPageState extends State<AddGrammarLessionPage> {
  final TextEditingController idController = TextEditingController();
  final TextEditingController titleController = TextEditingController();
  final TextEditingController contentController = TextEditingController();
  final TextEditingController exerciseController = TextEditingController();
  final TextEditingController answerController = TextEditingController();

  @override
  void initState() {
    super.initState();
    GrammarApi.initialize();
  }

  Future<void> addLesson() async {
    final success = await GrammarApi.addLesson(
      idController.text,
      titleController.text,
      contentController.text,
      exerciseController.text,
      answerController.text,  // Đáp án của bài học
    );

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Lesson added successfully')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to add lesson')),
      );
    }
  }

  Future<void> checkAnswer() async {
    final lessonId = idController.text;
    final userAnswer = answerController.text;

    final success = await GrammarApi.checkAnswer(lessonId, userAnswer);

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Correct answer!')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Incorrect answer, please try again.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Grammar Lesson')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: idController,
              decoration: const InputDecoration(labelText: 'Lesson ID'),
            ),
            TextField(
              controller: titleController,
              decoration: const InputDecoration(labelText: 'Title'),
            ),
            TextField(
              controller: contentController,
              decoration: const InputDecoration(labelText: 'Content'),
            ),
            TextField(
              controller: exerciseController,  // Trường nhập bài tập
              decoration: const InputDecoration(labelText: 'Exercise'),
              maxLines: 5,
            ),
            TextField(
              controller: answerController,  // Trường nhập đáp án của người dùng
              decoration: const InputDecoration(labelText: 'Your Answer'),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: addLesson,
              child: const Text('Add Lesson'),
            ),
            ElevatedButton(
              onPressed: checkAnswer,
              child: const Text('Check Answer'),
            ),
          ],
        ),
      ),
    );
  }
}
