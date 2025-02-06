import 'package:flutter/material.dart';
import 'package:my_project/Desktop/tab_screen/Study_Screen/Listening/widgets/GapFillExercise.dart';
import 'package:my_project/Desktop/tab_screen/Study_Screen/Listening/widgets/MatchingExercise.dart';
import 'package:my_project/Desktop/tab_screen/Study_Screen/Listening/widgets/TrueOrFalseExercise.dart';

class ExercisesSections extends StatelessWidget {
  final Map<String, dynamic> exercises;
  final Function(String, String) onAnswerChanged;

  const ExercisesSections({
    super.key,
    required this.exercises,
    required this.onAnswerChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (exercises["gap_fill"] != null)
            GapFillExercise(
              gapFill: exercises["gap_fill"],
              onAnswerChanged: onAnswerChanged,
            ),
          if (exercises["matching"] != null)
            MatchingExercise(
              matching: exercises["matching"],
              onAnswerChanged: onAnswerChanged,
            ),
          if (exercises["true_or_false"] != null)
            TrueOrFalseExercise(
              trueOrFalse: exercises["true_or_false"],
              onAnswerChanged: onAnswerChanged,
            ),
        ],
      ),
    );
  }
}
