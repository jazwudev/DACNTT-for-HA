import 'package:flutter/material.dart';

class ScoreCard extends StatelessWidget {
  final int correctCount;
  final int incorrectCount;

  const ScoreCard({
    Key? key,
    required this.correctCount,
    required this.incorrectCount,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
      ),
      child: Container(
        color: Colors.white,
        padding: const EdgeInsets.all(12.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildScoreColumn("Correct", correctCount, Colors.green),
            _buildScoreColumn("Incorrect", incorrectCount, Colors.red),
          ],
        ),
      ),
    );
  }

  Widget _buildScoreColumn(String label, int count, Color color) {
    return Column(
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            color: Colors.grey[600],
          ),
        ),
        Text(
          "$count",
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }
}