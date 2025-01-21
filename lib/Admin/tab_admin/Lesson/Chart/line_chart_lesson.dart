import 'package:flutter/material.dart';

class LineChartWidget extends StatelessWidget {
  final Map<String, int> skillCounts;
  final List<String> skills;

  const LineChartWidget({
    super.key,
    required this.skillCounts,
    required this.skills,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 200,
      padding: const EdgeInsets.all(16),
      child: CustomPaint(
        size: const Size(double.infinity, 200),
        painter: LineChartPainter(skillCounts: skillCounts, skills: skills),
      ),
    );
  }
}

class LineChartPainter extends CustomPainter {
  final Map<String, int> skillCounts;
  final List<String> skills;

  LineChartPainter({required this.skillCounts, required this.skills});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.blue
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    final points = skills.map((skill) {
      final count = skillCounts[skill] ?? 0;
      return Offset(skills.indexOf(skill) * 50.0, size.height - count * 10.0);
    }).toList();

    for (var i = 0; i < points.length - 1; i++) {
      canvas.drawLine(points[i], points[i + 1], paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return true;
  }
}