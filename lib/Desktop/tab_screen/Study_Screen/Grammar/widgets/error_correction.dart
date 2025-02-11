import 'package:flutter/material.dart';

class ErrorCorrectionWidget extends StatefulWidget {
  final List<dynamic> questions;
  final bool isSubmitted;
  final Function(Map<int, dynamic>) onAnswerChanged;

  const ErrorCorrectionWidget({
    super.key,
    required this.questions,
    this.isSubmitted = false,
    required this.onAnswerChanged,
  });

  @override
  _ErrorCorrectionWidgetState createState() => _ErrorCorrectionWidgetState();
}

class _ErrorCorrectionWidgetState extends State<ErrorCorrectionWidget> {
  Map<int, dynamic> userAnswers = {};
  final Map<int, TextEditingController> _controllers = {};

  @override
  void initState() {
    super.initState();
    // Khởi tạo controllers và userAnswers
    for (var question in widget.questions) {
      userAnswers[question['id']] = {
        'original': question['sentence'],
        'correction': ''
      };
      _controllers[question['id']] = TextEditingController();
    }
  }

  @override
  void dispose() {
    // Giải phóng bộ nhớ cho controllers
    _controllers.forEach((key, controller) {
      controller.dispose();
    });
    super.dispose();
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
    final userAnswer = userAnswers[question['id']];
    final correctAnswer = question['correct_answer'];
    final controller = _controllers[question['id']]!;

    Color getTextFieldColor() {
      if (!widget.isSubmitted) {
        return Colors.white;
      }

      return userAnswer['correction'].toLowerCase().trim() ==
              correctAnswer.toLowerCase().trim()
          ? Colors.green.shade50
          : Colors.red.shade50;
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
            // Tiêu đề với font size 14
            Text(
              'Find and Correct the Error',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14, // giảm từ 16 xuống 14
                color: Colors.blue.shade700,
              ),
            ),
            const SizedBox(height: 12),
            _buildErrorSentence(question),
            const SizedBox(height: 12),
            TextField(
  autofillHints: null,
              controller: controller,
              enabled: !widget.isSubmitted,
              decoration: InputDecoration(
                hintText: 'Enter correction',
                filled: true,
                fillColor: getTextFieldColor(),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(
                    color: widget.isSubmitted
                        ? (userAnswer['correction'].toLowerCase().trim() ==
                                correctAnswer.toLowerCase().trim()
                            ? Colors.green
                            : Colors.red)
                        : Colors.grey,
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(
                    color: widget.isSubmitted
                        ? (userAnswer['correction'].toLowerCase().trim() ==
                                correctAnswer.toLowerCase().trim()
                            ? Colors.green
                            : Colors.red)
                        : Colors.blue,
                    width: 2,
                  ),
                ),
              ),
              onChanged: (value) {
                setState(() {
                  userAnswers[question['id']]['correction'] = value;
                  widget.onAnswerChanged(userAnswers);
                });
              },
            ),
            if (widget.isSubmitted) ...[
              const SizedBox(height: 8),
              _buildFeedback(question),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildErrorSentence(dynamic question) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.red.shade50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.red.shade200),
      ),
      child: Text(
        question['sentence'],
        style: TextStyle(
          color: Colors.red.shade700,
          fontStyle: FontStyle.italic,
          fontSize: 14, // giảm từ 16 xuống 14
        ),
      ),
    );
  }

  Widget _buildFeedback(dynamic question) {
    final userAnswer = userAnswers[question['id']];
    final correctAnswer = question['correct_answer'];
    final isCorrect = userAnswer['correction'].toLowerCase().trim() ==
        correctAnswer.toLowerCase().trim();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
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
                    : 'Incorrect. The correct correction is: $correctAnswer',
                style: TextStyle(
                  color:
                      isCorrect ? Colors.green.shade700 : Colors.red.shade700,
                  fontSize: 14, // sử dụng font size 14
                ),
              ),
            ),
          ],
        ),
        if (!isCorrect) ...[
          const SizedBox(height: 8),
          RichText(
            text: TextSpan(
              style: const TextStyle(
                color: Colors.black,
                fontSize: 12, // sử dụng font size 12 cho phần chi tiết
              ),
              children: [
                TextSpan(
                  text: 'Original: ',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.grey.shade700,
                  ),
                ),
                TextSpan(text: question['sentence']),
                TextSpan(
                  text: '\nYour correction: ',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.red.shade700,
                  ),
                ),
                TextSpan(
                  text: userAnswer['correction'],
                  style: TextStyle(color: Colors.red.shade700),
                ),
                TextSpan(
                  text: '\nCorrect correction: ',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.green.shade700,
                  ),
                ),
                TextSpan(
                  text: correctAnswer,
                  style: TextStyle(color: Colors.green.shade700),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
