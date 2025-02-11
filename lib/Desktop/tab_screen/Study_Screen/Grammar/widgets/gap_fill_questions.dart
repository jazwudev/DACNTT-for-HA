import 'package:flutter/material.dart';

class GapFillQuestionsWidget extends StatefulWidget {
  final List<dynamic> questions;
  final bool isSubmitted;
  final Function(Map<int, dynamic>) onAnswerChanged;

  const GapFillQuestionsWidget({
    super.key,
    required this.questions,
    this.isSubmitted = false,
    required this.onAnswerChanged,
  });

  @override
  _GapFillQuestionsWidgetState createState() => _GapFillQuestionsWidgetState();
}

class _GapFillQuestionsWidgetState extends State<GapFillQuestionsWidget> {
  Map<int, dynamic> userAnswers = {};
  final Map<int, TextEditingController> _controllers = {};

  @override
  void initState() {
    super.initState();
    for (var question in widget.questions) {
      // Kiểm tra null safety
      if (question != null && question['id'] != null) {
        userAnswers[question['id']] = '';
        _controllers[question['id']] = TextEditingController();
      }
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
    final selectedAnswer = userAnswers[question['id']] ?? '';
    final correctAnswer = question['correct_answer'] ?? '';
    final controller = _controllers[question['id']] ?? TextEditingController();

    Color getTextFieldColor() {
      if (!widget.isSubmitted) {
        return Colors.white;
      }

      return selectedAnswer.toLowerCase().trim() ==
              correctAnswer.toLowerCase().trim()
          ? Colors.green.shade50
          : Colors.red.shade50;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            _buildGapFillSentence(question),
            const SizedBox(height: 12),
            TextField(
  autofillHints: null,
              controller: controller,
              enabled: !widget.isSubmitted,
              decoration: InputDecoration(
                hintText: 'Fill in the blank',
                hintStyle: const TextStyle(fontSize: 12),
                filled: true,
                fillColor: getTextFieldColor(),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(
                    color: widget.isSubmitted
                        ? (selectedAnswer.toLowerCase().trim() ==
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
                        ? (selectedAnswer.toLowerCase().trim() ==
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
                  userAnswers[question['id']] = value;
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

  Widget _buildGapFillSentence(dynamic question) {
    final String sentence = question['sentence'];
    const String gapPlaceholder = '______';

    // Tách câu và thêm placeholder
    List<TextSpan> textSpans = [];
    final parts = sentence.split(gapPlaceholder);

    for (int i = 0; i < parts.length; i++) {
      textSpans.add(
        TextSpan(
          text: parts[i],
          style: const TextStyle(
            color: Colors.black,
            fontSize: 12,
            fontWeight: FontWeight.normal,
          ),
        ),
      );

      // Thêm placeholder
      if (i < parts.length - 1) {
        textSpans.add(
          TextSpan(
            text: '________',
            style: TextStyle(
              color: Colors.blue.shade700,
              fontWeight: FontWeight.bold,
            ),
          ),
        );
      }
    }

    return RichText(
      textAlign: TextAlign.center,
      text: TextSpan(
        children: textSpans,
      ),
    );
  }

  Widget _buildFeedback(dynamic question) {
    final selectedAnswer = userAnswers[question['id']];
    final correctAnswer = question['correct_answer'];
    final isCorrect = selectedAnswer.toLowerCase().trim() ==
        correctAnswer.toLowerCase().trim();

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
