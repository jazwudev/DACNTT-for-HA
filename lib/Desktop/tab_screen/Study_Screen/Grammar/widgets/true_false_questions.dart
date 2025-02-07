import 'package:flutter/material.dart';

class TrueFalseQuestionsWidget extends StatefulWidget {
  final List<dynamic> questions;
  final bool isSubmitted;
  final Function(Map<int, dynamic>) onAnswerChanged;

  const TrueFalseQuestionsWidget({
    super.key,
    required this.questions,
    this.isSubmitted = false,
    required this.onAnswerChanged,
  });

  @override
  _TrueFalseQuestionsWidgetState createState() =>
      _TrueFalseQuestionsWidgetState();
}

class _TrueFalseQuestionsWidgetState extends State<TrueFalseQuestionsWidget> {
  Map<int, dynamic> userAnswers = {};

  @override
  void initState() {
    super.initState();
    // Khởi tạo userAnswers ban đầu
    for (var question in widget.questions) {
      userAnswers[question['id']] = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: widget.questions.length,
      itemBuilder: (context, index) {
        final question = widget.questions[index];
        return _buildQuestionCard(question);
      },
    );
  }

  Widget _buildQuestionCard(dynamic question) {
    final selectedAnswer = userAnswers[question['id']];
    final correctAnswer = question['correct_answer'];

    Color getOptionColor(bool value) {
      if (!widget.isSubmitted) {
        return selectedAnswer == value ? Colors.blue.shade100 : Colors.white;
      }

      if (value == selectedAnswer) {
        return value == correctAnswer
            ? Colors.green.shade100
            : Colors.red.shade100;
      }

      if (value == correctAnswer) {
        return Colors.green.shade100;
      }

      return Colors.white;
    }

    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              question['statement'] ?? 'No statement',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildOptionButton(
                  question,
                  true,
                  'True',
                  Icons.check_circle,
                  getOptionColor(true),
                ),
                const SizedBox(width: 20),
                _buildOptionButton(
                  question,
                  false,
                  'False',
                  Icons.cancel,
                  getOptionColor(false),
                ),
              ],
            ),
            if (widget.isSubmitted && selectedAnswer != null) ...[
              const SizedBox(height: 8),
              _buildFeedback(question),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildOptionButton(dynamic question, bool value, String label,
      IconData icon, Color backgroundColor) {
    final bool isSelected = userAnswers[question['id']] == value;
    final correctAnswer = question['correct_answer'];

    return ElevatedButton(
      onPressed: widget.isSubmitted
          ? null
          : () {
              setState(() {
                userAnswers[question['id']] = value;
                widget.onAnswerChanged(userAnswers);
              });
            },
      style: ElevatedButton.styleFrom(
        foregroundColor: widget.isSubmitted
            ? (value == correctAnswer
                ? Colors.green.shade800
                : Colors.red.shade800)
            : (isSelected ? Colors.white : Colors.black),
        backgroundColor: backgroundColor,
        disabledBackgroundColor: backgroundColor,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: widget.isSubmitted && isSelected
              ? BorderSide(
                  color: value == correctAnswer ? Colors.green : Colors.red,
                  width: 2)
              : BorderSide.none,
        ),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            size: 20,
            color: widget.isSubmitted
                ? (value == correctAnswer
                    ? Colors.green.shade800
                    : Colors.red.shade800)
                : null,
          ),
          const SizedBox(width: 10),
          Text(label),
        ],
      ),
    );
  }

  Widget _buildFeedback(dynamic question) {
    final selectedAnswer = userAnswers[question['id']];
    final correctAnswer = question['correct_answer'];
    final isCorrect = selectedAnswer == correctAnswer;

    return Row(
      children: [
        Icon(
          isCorrect ? Icons.check_circle : Icons.cancel,
          color: isCorrect ? Colors.green : Colors.red,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            isCorrect
                ? 'Correct! Good job.'
                : 'Incorrect. The correct answer is: ${correctAnswer ? 'True' : 'False'}',
            style: TextStyle(
              color: isCorrect ? Colors.green.shade700 : Colors.red.shade700,
            ),
          ),
        ),
      ],
    );
  }
}
