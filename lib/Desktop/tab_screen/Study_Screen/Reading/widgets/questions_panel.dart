import 'package:flutter/material.dart';
import 'package:my_project/Desktop/tab_screen/Study_Screen/Reading/widgets/reading_model.dart';
import 'package:my_project/Desktop/tab_screen/Study_Screen/Reading/widgets/score_card.dart';

class QuestionsPanel extends StatelessWidget {
  final List<Question> questions;
  final List<String?> selectedAnswers;
  final List<bool> isCorrect;
  final int correctCount;
  final int incorrectCount;
  final Function(int, String?) onAnswerSelected;
  final VoidCallback onCheckAnswers;

  const QuestionsPanel({
    Key? key,
    required this.questions,
    required this.selectedAnswers,
    required this.isCorrect,
    required this.correctCount,
    required this.incorrectCount,
    required this.onAnswerSelected,
    required this.onCheckAnswers,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Expanded(
      flex: 1,
      child: Card(
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        child: Container(
          color: Colors.white,
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Questions",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: questions.isNotEmpty
                        ? _buildQuestionsList()
                        : [
                            const Center(
                              child: Text(
                                "No questions available",
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.black87,
                                ),
                              ),
                            ),
                          ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Center(
                child: ElevatedButton(
                  onPressed: onCheckAnswers,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xffe5e5e5),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: const Text(
                    "Check Answers",
                    style: TextStyle(
                      color: Color(0xffafafaf),
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              ScoreCard(
                correctCount: correctCount,
                incorrectCount: incorrectCount,
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _buildQuestionsList() {
    return questions.map<Widget>((question) {
      final index = questions.indexOf(question);
      return Card(
        elevation: 1,
        margin: const EdgeInsets.only(bottom: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        child: Container(
          color: Colors.white,
          padding: const EdgeInsets.all(12.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                question.question,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 8),
              ...question.options.map<Widget>((option) {
                return _buildOptionItem(option, index);
              }),
              if (selectedAnswers[index] != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    isCorrect[index] ? "Correct!" : "Incorrect!",
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: isCorrect[index] ? Colors.green : Colors.red,
                    ),
                  ),
                ),
            ],
          ),
        ),
      );
    }).toList();
  }

  Widget _buildOptionItem(String option, int questionIndex) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Radio<String>(
            value: option,
            groupValue: selectedAnswers[questionIndex],
            onChanged: (value) => onAnswerSelected(questionIndex, value),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              option,
              style: const TextStyle(
                fontSize: 14,
                color: Colors.black87,
              ),
            ),
          ),
        ],
      ),
    );
  }
}