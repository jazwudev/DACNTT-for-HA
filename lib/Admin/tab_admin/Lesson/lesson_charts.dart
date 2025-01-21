import 'package:flutter/material.dart';
import 'package:my_project/Admin/tab_admin/Lesson/Chart/bar_chart_lesson.dart';
import 'package:my_project/Admin/tab_admin/Lesson/Chart/pie_chart_lesson.dart';
import 'package:my_project/Admin/tab_admin/models/LessonModel.dart';

class LessonCharts extends StatelessWidget {
  final List<Lesson> lessons;
  final List<String> skills;

  const LessonCharts({
    super.key, 
    required this.lessons, 
    this.skills = const [
      'Reading',
      'Listening',
      'Speaking',
      'Writing',
      'Grammar',
      'Kiểm tra',
    ]
  });

  Widget _buildCharts() {
    final Map<String, int> skillCounts = {};
    for (var lesson in lessons) {
      skillCounts[lesson.skill ?? 'Unknown'] = 
          (skillCounts[lesson.skill ?? 'Unknown'] ?? 0) + 1;
    }

    final Map<String, int> statusCounts = {};
    for (var lesson in lessons) {
      statusCounts[lesson.status] = 
          (statusCounts[lesson.status] ?? 0) + 1;
    }

    return Column(
      children: [
        const SizedBox(height: 16),
        const Text(
          'Thống kê bài học',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: BarChartWidget(
                skillCounts: skillCounts,
                skills: skills,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: PieChartWidget(
                statusCounts: statusCounts,
              ),
            ),
          ],
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return _buildCharts();
  }
}
