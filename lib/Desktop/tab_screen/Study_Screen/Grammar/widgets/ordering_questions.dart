import 'package:flutter/material.dart';

class OrderingQuestionsWidget extends StatefulWidget {
  final List<dynamic> questions;
  final bool isSubmitted;
  final Function(Map<int, List<String>>) onAnswerChanged;

  const OrderingQuestionsWidget({
    super.key,
    required this.questions,
    this.isSubmitted = false,
    required this.onAnswerChanged,
  });

  @override
  // ignore: library_private_types_in_public_api
  _OrderingQuestionsWidgetState createState() =>
      _OrderingQuestionsWidgetState();
}

class _OrderingQuestionsWidgetState extends State<OrderingQuestionsWidget> {
  Map<int, List<String>> userAnswers = {};

  @override
  void initState() {
    super.initState();
    _initializeUserAnswers();
  }

  void _initializeUserAnswers() {
    for (var question in widget.questions) {
      if (question != null &&
          question['id'] != null &&
          question['words'] is List) {
        userAnswers[question['id']] = List<String>.from(question['words']);
      }
    }
  }

  @override
  void didUpdateWidget(covariant OrderingQuestionsWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.questions != widget.questions) {
      _initializeUserAnswers();
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: widget.questions.length,
      itemBuilder: (context, index) {
        final question = widget.questions[index];
        if (question == null ||
            question['id'] == null ||
            question['words'] == null ||
            question['correct_order'] == null) {
          return const SizedBox.shrink();
        }
        return _buildQuestionCard(question);
      },
    );
  }

  Widget _buildQuestionCard(dynamic question) {
    final List<String> words = List<String>.from(question['words']);
    final List<String> currentOrder =
        userAnswers[question['id']] ?? List<String>.from(question['words']);
    final List<String> correctOrder =
        List<String>.from(question['correct_order']);

    bool isOrderCorrect() {
      if (currentOrder.length != correctOrder.length) return false;
      return List.generate(
              currentOrder.length,
              (index) =>
                  currentOrder[index].toLowerCase().trim() ==
                  correctOrder[index].toLowerCase().trim())
          .every((element) => element);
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
              'Arrange the Words',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Colors.blue.shade700,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Original words: ${words.join(', ')}',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 12),
            _buildReorderableList(question, currentOrder),
            if (widget.isSubmitted)
              _buildFeedback(question, isOrderCorrect(), correctOrder),
          ],
        ),
      ),
    );
  }

  Widget _buildReorderableList(dynamic question, List<String> currentOrder) {
    return ReorderableListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: currentOrder.length,
      itemBuilder: (context, index) {
        final word = currentOrder[index];
        return ListTile(
          key: ValueKey(word),
          title: Text(word, style: const TextStyle(fontSize: 12),),
        );
      },
      onReorder: (oldIndex, newIndex) {
        setState(() {
          if (newIndex > oldIndex) {
            newIndex -= 1;
          }
          final String word = currentOrder.removeAt(oldIndex);
          currentOrder.insert(newIndex, word);
          userAnswers[question['id']] = List.from(currentOrder);
          widget.onAnswerChanged(userAnswers);
        });
      },
    );
  }

  Widget _buildFeedback(
      dynamic question, bool isCorrect, List<String> correctOrder) {
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Column(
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
                      ? 'Correct! Well done.'
                      : 'Incorrect. The correct order is: ${correctOrder.join(', ')}',
                  style: TextStyle(
                    color:
                        isCorrect ? Colors.green.shade700 : Colors.red.shade700,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
