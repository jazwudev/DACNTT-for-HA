import 'package:flutter/material.dart';

class ResultScreen extends StatelessWidget {
  final Map<String, dynamic> exercise;
  final Map<int, dynamic> userAnswers;

  const ResultScreen({
    Key? key,
    required this.exercise,
    required this.userAnswers,
  }) : super(key: key);

  int _calculateScore() {
    int score = 0;
    final questions = exercise['questions'];

    for (var question in questions) {
      final userAnswer = userAnswers[question['id']];
      
      switch (exercise['type']) {
        case 'multiple_choice':
          if (userAnswer == question['correct_answer']) score++;
          break;
        case 'matching':
          // Logic kiểm tra matching
          break;
        case 'true_false':
          if (userAnswer == question['correct_answer']) score++;
          break;
        // Các logic cho các loại khác
      }
    }

    return score;
  }

  @override
  Widget build(BuildContext context) {
    final totalQuestions = exercise['questions'].length;
    final score = _calculateScore();
    final percentage = (score / totalQuestions * 100).toStringAsFixed(1);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Exercise Result'),
        centerTitle: true,
      ),
      body: Center(
        child: Card(
          elevation: 10,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Your Score',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue.shade700,
                  ),
                ),
                const SizedBox(height: 20),
                CircleAvatar(
                  radius: 60,
                  backgroundColor: _getScoreColor(percentage),
                  child: Text(
                    '$score/$totalQuestions',
                    style: const TextStyle(
                      fontSize: 24,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  'Percentage: $percentage%',
                  style: TextStyle(
                    fontSize: 18,
                    color: _getScoreColor(percentage),
                  ),
                ),
                const SizedBox(height: 20),
                _buildFeedback(percentage),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Color _getScoreColor(String percentage) {
    final score = double.parse(percentage);
    if (score >= 80) return Colors.green;
    if (score >= 50) return Colors.orange;
    return Colors.red;
  }

  Widget _buildFeedback(String percentage) {
    final score = double.parse(percentage);
    String feedback = '';

    if (score >= 80) {
      feedback = 'Excellent! Keep up the great work!';
    } else if (score >= 50) {
      feedback = 'Good effort. You can improve with more practice.';
    } else {
      feedback = 'Need more study. Review the lesson and try again.';
    }

    return Text(
      feedback,
      textAlign: TextAlign.center,
      style: const TextStyle(
        fontSize: 16,
        fontStyle: FontStyle.italic,
      ),
    );
  }
}
