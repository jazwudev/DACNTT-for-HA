import 'package:flutter/material.dart';

class GroupingQuestionsWidget extends StatefulWidget {
  final List<dynamic> groups;
  final Function(Map<int, dynamic>) onAnswerChanged;

  const GroupingQuestionsWidget({
    super.key,
    required this.groups,
    required this.onAnswerChanged,
  });

  @override
  _GroupingQuestionsWidgetState createState() =>
      _GroupingQuestionsWidgetState();
}

class _GroupingQuestionsWidgetState extends State<GroupingQuestionsWidget> {
  Map<int, dynamic> userAnswers = {};

  @override
  Widget build(BuildContext context) {
    return Column(
      children: widget.groups.map((group) {
        return Card(
          color: Colors.white,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Text(
                  group['name'],
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                _buildGroupDropZone(group),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildGroupDropZone(dynamic group) {
    return DragTarget<String>(
      builder: (context, candidateData, rejectedData) {
        return Container(
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Column(
            children: [
              // Hiển thị các item đã được kéo vào
              ...userAnswers[group['id']]?.map((item) => Text(item)) ?? [],
            ],
          ),
        );
      },
      onAcceptWithDetails: (data) {
        setState(() {
          userAnswers[group['id']] ??= [];
          userAnswers[group['id']].add(data);
          widget.onAnswerChanged(userAnswers);
        });
      },
    );
  }
}
