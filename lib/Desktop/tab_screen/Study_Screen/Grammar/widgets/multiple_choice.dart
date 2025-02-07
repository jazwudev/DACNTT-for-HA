import 'package:flutter/material.dart';

class MultipleChoiceWidget extends StatefulWidget {
  final List<dynamic> questions;
  final bool isSubmitted;
  final Function(Map<int, dynamic>) onAnswerChanged;

  const MultipleChoiceWidget({
    super.key,
    required this.questions,
    this.isSubmitted = false,
    required this.onAnswerChanged,
  });

  @override
  _MultipleChoiceWidgetState createState() => _MultipleChoiceWidgetState();
}

class _MultipleChoiceWidgetState extends State<MultipleChoiceWidget> {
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
    final List<dynamic> options = question['options'] ?? [];

    Color getOptionColor(String option) {
      if (!widget.isSubmitted) {
        return Colors.white;
      }

      if (option == selectedAnswer) {
        return option == correctAnswer
            ? Colors.green.shade100
            : Colors.red.shade100;
      }

      if (option == correctAnswer) {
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
              question['sentence'] ?? 'No sentence',
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            ...options.map((option) {
              return Container(
                margin: const EdgeInsets.symmetric(vertical: 4),
                decoration: BoxDecoration(
                  color: getOptionColor(option),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: widget.isSubmitted && option == selectedAnswer
                        ? (option == correctAnswer ? Colors.green : Colors.red)
                        : Colors.grey.shade300,
                  ),
                ),
                child: RadioListTile<String>(
                  title: Text(
                    option,
                    style: TextStyle(
                      color: widget.isSubmitted && option == selectedAnswer
                          ? (option == correctAnswer
                              ? Colors.green.shade800
                              : Colors.red.shade800)
                          : Colors.black,
                    ),
                  ),
                  value: option,
                  groupValue: userAnswers[question['id']],
                  onChanged: widget.isSubmitted
                      ? null
                      : (value) {
                          setState(() {
                            userAnswers[question['id']] = value;
                          });
                          widget.onAnswerChanged(userAnswers);
                        },
                ),
              );
            }),
            if (widget.isSubmitted && selectedAnswer != null) ...[
              const SizedBox(height: 8),
              _buildFeedback(question),
            ],
          ],
        ),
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
                : 'Incorrect. The correct answer is: $correctAnswer',
            style: TextStyle(
              color: isCorrect ? Colors.green.shade700 : Colors.red.shade700,
            ),
          ),
        ),
      ],
    );
  }
}
