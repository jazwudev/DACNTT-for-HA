import 'package:flutter/material.dart';
import 'package:my_project/Api/GrammarApi.dart';

class CheckAnswerPage extends StatefulWidget {
  final String lessonId;

  const CheckAnswerPage({super.key, required this.lessonId});

  @override
  _CheckAnswerPageState createState() => _CheckAnswerPageState();
}

class _CheckAnswerPageState extends State<CheckAnswerPage> {
  final TextEditingController answerController = TextEditingController();
  bool isLoading = false;
  bool isCorrect = false;

  Future<void> checkAnswer() async {
    setState(() {
      isLoading = true;
    });

    final isCorrectAnswer = await GrammarApi.checkAnswer(widget.lessonId, answerController.text);

    setState(() {
      isLoading = false;
      isCorrect = isCorrectAnswer;
    });

    if (isCorrect) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Correct Answer!')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Wrong Answer. Try again!')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Check Your Answer')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: answerController,
              decoration: const InputDecoration(labelText: 'Your Answer'),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: isLoading ? null : checkAnswer,
              child: isLoading ? const CircularProgressIndicator() : const Text('Check Answer'),
            ),
            if (isCorrect != null)
              Padding(
                padding: const EdgeInsets.only(top: 20),
                child: Text(isCorrect ? 'Correct!' : 'Incorrect!'),
              ),
          ],
        ),
      ),
    );
  }
}
