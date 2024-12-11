import 'package:flutter/material.dart';

class QuizPage extends StatefulWidget {
  final Map<String, dynamic> quizData;

  const QuizPage({super.key, required this.quizData});

  @override
  _QuizPageState createState() => _QuizPageState();
}

class _QuizPageState extends State<QuizPage> {
  String? selectedAnswer;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.quizData['question'])),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.quizData['question'], style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 20),

            // Hiển thị các lựa chọn câu trả lời
            ...widget.quizData['answerOptions'].map<Widget>((answer) {
              return RadioListTile<String>(
                value: answer,
                groupValue: selectedAnswer,
                title: Text(answer),
                onChanged: (String? value) {
                  setState(() {
                    selectedAnswer = value;
                  });
                },
              );
            }).toList(),

            const Spacer(),
            ElevatedButton(
              onPressed: () {
                if (selectedAnswer == widget.quizData['correctAnswer']) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Correct!')));
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Incorrect. The correct answer is ${widget.quizData['correctAnswer']}')));
                }
              },
              child: Text('Submit'),
            ),
          ],
        ),
      ),
    );
  }
}
